/*
**  RingJava - Java Extension for the Ring Programming Language
**
**  Hosts the Java virtual machine inside the Ring process (JNI invocation API) and forwards the calls of Ring to the Java bridge (ringjava.jar,
**  class ringjava.Bridge). The extension does as little as it can: it starts the JVM, packs the arguments of a call, reads the answer and runs
**  the Ring callbacks that Java asks for. What depends on the Java types (which method, which overload, how a value converts) is decided by the
**  bridge. The wire format of a request and of an answer is described in java/ringjava/Bridge.java.
**
**  The Ring functions:
**    java_start(cJavaHome, aOptions, cJar)   start the JVM once (all the parameters are optional texts / a list of JVM options)
**    java_info()                             a list: [the Java home that was used, the path of the JVM library, the path of ringjava.jar]
**    java_invoke(cRequest)                   one packed request, one packed response (binary safe)
**    java_do(cOperation, aArguments)         the fast path: pack the arguments, call, and read the answer as a Ring value:
**                                              a text, a number, a list, or a list [ "\x01", nHandle, cClassName ] for a Java object
**                                              ("\x01", 0, "") is null. A Java exception is a Ring error (see try/catch, cCatchError)
**    java_lastobjects()                      1 when the last answer had Java objects in it (jFinish walks the answer only then)
**    java_guard(nHandle), java_unguard(pGuard), java_pending(), java_flush()
**                                            managed pointers: when Ring drops a Java object, its handle is queued, and the queued
**                                            handles are released in groups
**    java_callbackrequest(), java_callbackresult(cResult)
**                                            the request of a Ring callback that Java runs, and its result
**    java_isnamed(xValue)                    1 for a list of [name, value] pairs
**    java_now()                              milliseconds of wall clock time (clock() is the time of the processor on Linux)
*/

#ifdef _WIN32
	#ifndef _WIN32_WINNT
		#define _WIN32_WINNT 0x0601
	#endif
#endif
#ifndef _WIN32
	#ifndef _GNU_SOURCE
		#define _GNU_SOURCE        /* dladdr, Dl_info */
	#endif
#endif
#include "ring.h"
#include <jni.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <time.h>
#include <stdarg.h>

#ifdef _WIN32
	#include <windows.h>
	#define JV_PATHSEP "\\"
	#define JV_LIBREL  "bin\\server\\jvm.dll"
	#define JV_CURRENT_THREAD() ((unsigned long) GetCurrentThreadId())
#else
	#include <dlfcn.h>
	#include <unistd.h>
	#include <pthread.h>
	#define JV_PATHSEP "/"
	#ifdef __APPLE__
		#define JV_LIBREL "lib/server/libjvm.dylib"
	#else
		#define JV_LIBREL "lib/server/libjvm.so"
	#endif
	#define JV_CURRENT_THREAD() ((unsigned long) pthread_self())
#endif

/* A lock for the queue of callbacks that other Java threads ask the Ring thread to run. A thread that waits for the queue (or for the result of its
   request) unlocks, sleeps one millisecond and locks again: that is simple, the same on every system, and a callback is a rare event. */
#ifdef _WIN32
	typedef CRITICAL_SECTION JvLock ;
	#define JV_LOCK_INIT(l)   InitializeCriticalSection(l)
	#define JV_LOCK(l)        EnterCriticalSection(l)
	#define JV_UNLOCK(l)      LeaveCriticalSection(l)
	#define JV_SLEEP_MS(ms)   Sleep(ms)
#else
	typedef pthread_mutex_t JvLock ;
	#define JV_LOCK_INIT(l)   pthread_mutex_init(l,NULL)
	#define JV_LOCK(l)        pthread_mutex_lock(l)
	#define JV_UNLOCK(l)      pthread_mutex_unlock(l)
	#define JV_SLEEP_MS(ms)   usleep((ms) * 1000)
#endif
/* wait about nMillis (at most 2 at a time) with the lock released; the lock is held again when it returns */
static void JvWait ( JvLock *pLock, unsigned long nMillis )
{
	JV_UNLOCK(pLock);
	JV_SLEEP_MS(nMillis > 2 ? 2 : (nMillis ? nMillis : 1));
	JV_LOCK(pLock);
}
#define JV_COND_INIT(c)
#define JV_COND_BROADCAST(c)
#define JV_COND_WAIT(c,l,ms)  JvWait(l,ms)
typedef int JvCond ;

#define JV_PATHSIZE 2048
#define JV_BRIDGE_CLASS "ringjava/Bridge"

typedef jint (JNICALL *jv_createvm_fn)(JavaVM **pVM, void **pEnv, void *pArgs);

static JavaVM *g_pJVM = NULL ;
static JNIEnv *g_pEnv = NULL ;
static jclass g_oBridge = NULL ;
static jmethodID g_oInvoke = NULL ;
static jmethodID g_oInvokeGui = NULL ;
static jmethodID g_oAwait = NULL ;
static int g_nGui = 0 ;      /* 1: the calls of Ring run on the event thread of Swing/AWT (java_gui) */
static int g_nServing = 0 ;  /* > 0 while the Ring thread runs a callback of another thread */
static unsigned long g_nRingThread = 0 ;
static int g_nStarted = 0 ;
static char g_cError[4096] = "" ;
static char g_cJavaHome[JV_PATHSIZE] = "" ;
static char g_cJvmLib[JV_PATHSIZE] = "" ;
static char g_cJar[JV_PATHSIZE] = "" ;
/* the configuration that Ring gave before the start (java_configure): a JDK folder and JVM options */
static char g_cCfgHome[JV_PATHSIZE] = "" ;
static char g_aCfgOpts[16][JV_PATHSIZE] ;
static int g_nCfgOpts = 0 ;

/* Ring callbacks: Java asks us to run the Ring function jDispatchCallback(). g_pVM is the VM of the Ring call that is running and g_nDepth the number of
   calls into Java that are in progress (a callback is only possible inside one). The request that Java sends and the result that Ring answers are kept
   here between the C functions: Ring reads the request with java_callbackrequest() and gives the result with java_callbackresult(). */
static void *g_pVM = NULL ;
static int g_nDepth = 0 ;
static char *g_pCallbackRequest = NULL ;
static int g_nCallbackRequestSize = 0 ;
static char *g_pCallbackResult = NULL ;
static int g_nCallbackResultSize = 0 ;
static int g_nLastObjects = 0 ;

/* ---------------------------------------------------------------- small helpers */

static void JvCat ( char *cOut, size_t nSize, ... )
{
	va_list oArgs ;
	const char *cPiece ;
	size_t nLen = 0, nPiece ;
	if ( nSize == 0 ) { return ; }
	va_start(oArgs,nSize);
	while ( (cPiece = va_arg(oArgs,const char *)) != NULL ) {
		nPiece = strlen(cPiece);
		if ( nPiece > nSize - 1 - nLen ) { nPiece = nSize - 1 - nLen ; }
		memcpy(cOut + nLen,cPiece,nPiece);
		nLen += nPiece ;
	}
	va_end(oArgs);
	cOut[nLen] = 0 ;
}

static int JvFileExists ( const char *cPath )
{
	FILE *fp = fopen(cPath,"rb");
	if ( fp ) { fclose(fp); return 1 ; }
	return 0 ;
}

/* growing buffer */
typedef struct { char *p ; size_t nSize ; size_t nCap ; } JvBuf ;

static void jvbuf_init ( JvBuf *b ) { b->p = NULL ; b->nSize = 0 ; b->nCap = 0 ; }
static void jvbuf_free ( JvBuf *b ) { free(b->p); b->p = NULL ; b->nSize = b->nCap = 0 ; }

static int jvbuf_add ( JvBuf *b, const char *pData, size_t nLen )
{
	if ( b->nSize + nLen + 1 > b->nCap ) {
		size_t nNew = b->nCap ? b->nCap * 2 : 256 ;
		char *pNew ;
		while ( nNew < b->nSize + nLen + 1 ) { nNew *= 2 ; }
		pNew = (char *) realloc(b->p,nNew);
		if ( ! pNew ) { return 0 ; }
		b->p = pNew ;
		b->nCap = nNew ;
	}
	if ( nLen ) { memcpy(b->p + b->nSize,pData,nLen); }
	b->nSize += nLen ;
	return 1 ;
}

/* an item: <tag><length>:<data> */
static int jvbuf_item ( JvBuf *b, char cTag, const char *pData, size_t nLen )
{
	char cHead[40] ;
	int nHead = sprintf(cHead,"%c%lu:",cTag,(unsigned long) nLen);
	return jvbuf_add(b,cHead,(size_t) nHead) && jvbuf_add(b,pData,nLen) ;
}

static int jvbuf_number ( JvBuf *b, double nValue )
{
	char cNum[48] ;
	if ( (nValue == floor(nValue)) && (fabs(nValue) < 1000000000000000.0) ) {
		int nLen = sprintf(cNum,"%.0f",nValue);
		return jvbuf_item(b,'n',cNum,(size_t) nLen) ;
	}
	/* other numbers travel as the 8 bytes of the double (little endian: the byte order of the machines that run Ring) */
	return jvbuf_item(b,'d',(const char *) &nValue,8) ;
}

static int jvbuf_handle ( JvBuf *b, double nHandle )
{
	char cNum[48] ;
	int nLen ;
	if ( nHandle == 0 ) { return jvbuf_add(b,"z0:",3) ; }
	nLen = sprintf(cNum,"%.0f",nHandle);
	return jvbuf_item(b,'o',cNum,(size_t) nLen) ;
}

/* the variable list of an attribute of an object (by its lower case name), or NULL */
static List *jv_attribute ( List *pObject, const char *cName )
{
	List *pData = RING_OBJECT_GETOBJECTDATA(pObject) ;
	unsigned int x, nSize = ring_list_getsize(pData) ;
	for ( x = 1 ; x <= nSize ; x++ ) {
		List *pVar ;
		if ( ! ring_list_islist(pData,x) ) { continue ; }
		pVar = ring_list_getlist(pData,x);
		if ( ring_list_getsize(pVar) >= RING_VAR_VALUE && ring_list_isstring(pVar,RING_VAR_NAME) &&
		     (strcmp(ring_list_getstring(pVar,RING_VAR_NAME),cName) == 0) ) {
			return pVar ;
		}
	}
	return NULL ;
}

static int jv_packlist ( JvBuf *b, List *pList ) ;

/* a Ring object that is an argument: a callback (cCode), a typed value (cJavaType + cJavaValue) or a Java object (nHandle) */
static int jv_packobject ( JvBuf *b, List *pObject )
{
	List *pVar = jv_attribute(pObject,"ccode") ;
	if ( pVar && ring_list_isstring(pVar,RING_VAR_VALUE) ) {
		return jvbuf_item(b,'c',ring_list_getstring(pVar,RING_VAR_VALUE),(size_t) ring_list_getstringsize(pVar,RING_VAR_VALUE)) ;
	}
	pVar = jv_attribute(pObject,"cjavatype");
	if ( pVar && ring_list_isstring(pVar,RING_VAR_VALUE) ) {
		List *pVal = jv_attribute(pObject,"cjavavalue");
		JvBuf oText ;
		int nResult ;
		if ( ! pVal ) { return -1 ; }
		jvbuf_init(&oText);
		nResult = jvbuf_add(&oText,ring_list_getstring(pVar,RING_VAR_VALUE),(size_t) ring_list_getstringsize(pVar,RING_VAR_VALUE)) && jvbuf_add(&oText,":",1) ;
		if ( nResult ) {
			if ( ring_list_isnumber(pVal,RING_VAR_VALUE) ) {
				char cNum[64] ;
				int nLen = sprintf(cNum,"%.17g",ring_list_getdouble(pVal,RING_VAR_VALUE));
				nResult = jvbuf_add(&oText,cNum,(size_t) nLen) ;
			} else if ( ring_list_isstring(pVal,RING_VAR_VALUE) ) {
				nResult = jvbuf_add(&oText,ring_list_getstring(pVal,RING_VAR_VALUE),(size_t) ring_list_getstringsize(pVal,RING_VAR_VALUE)) ;
			} else { nResult = -1 ; }
		}
		if ( nResult > 0 ) { nResult = jvbuf_item(b,'x',oText.p,oText.nSize) ; }
		jvbuf_free(&oText);
		return nResult ;
	}
	pVar = jv_attribute(pObject,"nhandle");
	if ( pVar && ring_list_isnumber(pVar,RING_VAR_VALUE) ) {
		return jvbuf_handle(b,ring_list_getdouble(pVar,RING_VAR_VALUE)) ;
	}
	return -1 ;
}

static int jv_packsub ( JvBuf *b, List *pSub )
{
	if ( ring_list_isobject(pSub) ) { return jv_packobject(b,pSub) ; }
	return jv_packlist(b,pSub) ;
}

/* the items of a list, one after the other: 1 packed, 0 no memory, -1 an item that can not be sent */
static int jv_packitems ( JvBuf *b, List *pList )
{
	unsigned int x, nSize = ring_list_getsize(pList) ;
	int nResult = 1 ;
	for ( x = 1 ; x <= nSize && nResult > 0 ; x++ ) {
		if ( ring_list_isstring(pList,x) ) {
			nResult = jvbuf_item(b,'s',ring_list_getstring(pList,x),(size_t) ring_list_getstringsize(pList,x)) ;
		} else if ( ring_list_isnumber(pList,x) ) {
			nResult = jvbuf_number(b,ring_list_getdouble(pList,x)) ;
		} else if ( ring_list_islist(pList,x) ) {
			nResult = jv_packsub(b,ring_list_getlist(pList,x)) ;
		} else {
			nResult = -1 ;
		}
	}
	return nResult ;
}

static int jv_packlist ( JvBuf *b, List *pList )
{
	JvBuf oInner ;
	int nResult ;
	jvbuf_init(&oInner);
	nResult = jv_packitems(&oInner,pList) ;
	if ( nResult > 0 ) { nResult = jvbuf_item(b,'l',oInner.p,oInner.nSize) ; }
	jvbuf_free(&oInner);
	return nResult ;
}

/* ---------------------------------------------------------------- the JVM */

#ifdef _WIN32
	#define JV_OPEN(path) ((void *) LoadLibraryExA(path,NULL,LOAD_WITH_ALTERED_SEARCH_PATH))
	#define JV_SYM(lib,name) ((void *) GetProcAddress((HMODULE) (lib),name))
#else
	#define JV_OPEN(path) dlopen(path,RTLD_NOW | RTLD_GLOBAL)
	#define JV_SYM(lib,name) dlsym(lib,name)
#endif

static int jv_ownfolder ( char *cOut, size_t nSize ) ;

/* is cHome a Java home (it has the JVM library)? */
static int jv_ishome ( const char *cHome )
{
	char cPath[JV_PATHSIZE] ;
	if ( ! cHome || ! cHome[0] ) { return 0 ; }
	JvCat(cPath,sizeof(cPath),cHome,JV_PATHSEP,JV_LIBREL,NULL);
	return JvFileExists(cPath) ;
}

/* find the Java home: the argument, RINGJAVA_HOME, the folder jre next to the library, JAVA_HOME, ringjava.cfg, then java on the PATH (the folder above bin) */
static int jv_findhome ( const char *cWanted, char *cOut, size_t nSize )
{
	const char *cEnv ;
	if ( jv_ishome(cWanted) ) { JvCat(cOut,nSize,cWanted,NULL); return 1 ; }
	cEnv = getenv("RINGJAVA_HOME");
	if ( jv_ishome(cEnv) ) { JvCat(cOut,nSize,cEnv,NULL); return 1 ; }
	/* a Java runtime made by jlink and put in the folder "jre" next to this library (a program made by ring2exe -java carries one) */
	{
		char cJre[JV_PATHSIZE] ;
		if ( jv_ownfolder(cJre,sizeof(cJre)) ) {
			JvCat(cJre + strlen(cJre),sizeof(cJre) - strlen(cJre),"jre",NULL);
			if ( jv_ishome(cJre) ) { JvCat(cOut,nSize,cJre,NULL); return 1 ; }
		}
	}
	cEnv = getenv("JAVA_HOME");
	if ( jv_ishome(cEnv) ) { JvCat(cOut,nSize,cEnv,NULL); return 1 ; }
	/* ringjava.cfg next to this library: the first line is the folder of a JDK */
	{
		char cCfg[JV_PATHSIZE], cLine[JV_PATHSIZE] ;
		FILE *fp ;
		if ( jv_ownfolder(cCfg,sizeof(cCfg)) ) {
			size_t n ;
			JvCat(cCfg + strlen(cCfg),sizeof(cCfg) - strlen(cCfg),"ringjava.cfg",NULL);
			fp = fopen(cCfg,"rb");
			if ( fp ) {
				if ( fgets(cLine,sizeof(cLine),fp) ) {
					n = strlen(cLine);
					while ( n > 0 && (cLine[n-1] == 10 || cLine[n-1] == 13 || cLine[n-1] == 32) ) { cLine[--n] = 0 ; }
					if ( jv_ishome(cLine) ) { fclose(fp); JvCat(cOut,nSize,cLine,NULL); return 1 ; }
				}
				fclose(fp);
			}
		}
	}
#ifdef _WIN32
	{
		char cFound[JV_PATHSIZE], *pSlash ;
		DWORD n = SearchPathA(NULL,"java.exe",NULL,sizeof(cFound),cFound,NULL);
		if ( n > 0 && n < sizeof(cFound) ) {
			/* ...\bin\java.exe -> ... */
			pSlash = strrchr(cFound,'\\');
			if ( pSlash ) { *pSlash = 0 ; pSlash = strrchr(cFound,'\\'); if ( pSlash ) { *pSlash = 0 ; if ( jv_ishome(cFound) ) { JvCat(cOut,nSize,cFound,NULL); return 1 ; } } }
		}
	}
#else
	{
		const char *cPath = getenv("PATH");
		if ( cPath ) {
			char *cCopy = strdup(cPath), *cTok, *pSave = NULL ;
			for ( cTok = strtok_r(cCopy,":",&pSave) ; cTok ; cTok = strtok_r(NULL,":",&pSave) ) {
				char cJava[JV_PATHSIZE], cReal[JV_PATHSIZE], *pSlash ;
				JvCat(cJava,sizeof(cJava),cTok,"/java",NULL);
				if ( realpath(cJava,cReal) ) {
					pSlash = strrchr(cReal,'/');
					if ( pSlash ) { *pSlash = 0 ; pSlash = strrchr(cReal,'/'); if ( pSlash ) { *pSlash = 0 ; if ( jv_ishome(cReal) ) { JvCat(cOut,nSize,cReal,NULL); free(cCopy); return 1 ; } } }
				}
			}
			free(cCopy);
		}
	}
#endif
	return 0 ;
}

/* the folder of this library (with a trailing separator) */
static int jv_ownfolder ( char *cOut, size_t nSize )
{
#ifdef _WIN32
	HMODULE hMod = NULL ;
	char *pSlash ;
	if ( ! GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,(LPCSTR) &jv_ownfolder,&hMod) ) { return 0 ; }
	if ( ! GetModuleFileNameA(hMod,cOut,(DWORD) nSize) ) { return 0 ; }
	pSlash = strrchr(cOut,'\\');
	if ( pSlash ) { pSlash[1] = 0 ; return 1 ; }
	return 0 ;
#else
	Dl_info oInfo ;
	char *pSlash ;
	if ( ! dladdr((void *) &jv_ownfolder,&oInfo) || ! oInfo.dli_fname ) { return 0 ; }
	JvCat(cOut,nSize,oInfo.dli_fname,NULL);
	pSlash = strrchr(cOut,'/');
	if ( pSlash ) { pSlash[1] = 0 ; return 1 ; }
	return 0 ;
#endif
}

static void jv_setresult ( const char *pData, int nSize )
{
	free(g_pCallbackResult);
	g_pCallbackResult = (char *) malloc(nSize > 0 ? nSize : 1);
	if ( g_pCallbackResult && (nSize > 0) ) { memcpy(g_pCallbackResult,pData,nSize); }
	g_nCallbackResultSize = g_pCallbackResult ? nSize : 0 ;
}

/* A callback that a thread of Java other than the Ring thread asks for: the request waits in a queue until the Ring thread runs java_pump(), and the
   thread of Java waits for the result (up to g_nCallbackTimeout milliseconds) */
typedef struct JvQueued {
	char *pRequest ;
	int nRequestSize ;
	char *pResult ;
	int nResultSize ;
	int nDone ;
	int nAsync ;   /* 1: the thread of Java does not wait for the result (an event of Swing) */
	struct JvQueued *pNext ;
} JvQueued ;
static JvQueued *g_pQueueHead = NULL, *g_pQueueTail = NULL ;
static JvLock g_oQueueLock ;
static JvCond g_oQueueCond ;
static int g_nQueueReady = 0 ;
static unsigned long g_nCallbackTimeout = 30000 ;
static volatile int g_nInCallback = 0 ;      /* threads of Java inside jv_callback (not the Ring thread) */
static volatile int g_nCallbackThreads = 0 ;  /* how many threads of Java asked for a callback (ever) */

/* When the Ring program ends, a thread of Java can still be inside a callback or just leaving it: the process must not end under it (on Linux it ended
   with the exit code 1). The waiting threads get the timeout answer at once, and the others are given a moment to leave. */
static void jv_atexit ( void )
{
	int nWait = 0 ;
	if ( g_nCallbackThreads == 0 ) { return ; }
	g_nCallbackTimeout = 0 ;
	while ( g_nInCallback > 0 && nWait < 1000 ) { JV_SLEEP_MS(5); nWait += 5 ; }
	JV_SLEEP_MS(100);
}

/* an error item "e<length>:<message>" for Java, in a buffer of at most 256 characters */
static int jv_erroritem ( char *cOut, const char *cMessage )
{
	return sprintf(cOut,"e%d:%s",(int) strlen(cMessage),cMessage) ;
}

/* Run the request of a callback on the Ring thread: the Ring function jDispatchCallback() runs to completion and gives the result with
   java_callbackresult(). The stack pointers of the VM are put back as they were, so that what the callback leaves on the stack does not disturb the Ring call
   in progress. The result is left in g_pCallbackResult. */
static void jv_runring ( const char *pRequest, int nSize )
{
	VM *pVM = (VM *) g_pVM ;
	unsigned int nSP = pVM->nSP, nFuncSP = pVM->nFuncSP ;
	free(g_pCallbackRequest);
	g_pCallbackRequest = (char *) malloc(nSize > 0 ? nSize : 1);
	memcpy(g_pCallbackRequest,pRequest,nSize);
	g_nCallbackRequestSize = nSize ;
	jv_setresult("z0:",3);
	ring_vm_runcode(pVM,"jDispatchCallback()");
	pVM->nSP = nSP ;
	pVM->nFuncSP = nFuncSP ;
}

/* Bridge.ringCallback(byte[]): Java runs Ring code. On the Ring thread (inside a call of Ring to Java) the code runs at once. On any other thread the
   request is queued for java_pump(). */
static jbyteArray JNICALL jv_callback ( JNIEnv *pEnv, jclass oClass, jbyteArray aRequest )
{
	char cNoRing[256], cTimeout[256] ;
	int nNoRing = jv_erroritem(cNoRing,"No active Ring call to run the callback in") ;
	int nTimeout = jv_erroritem(cTimeout,"The Ring program did not run the callback in time: a Ring program runs the callbacks of other threads in jPump(), jSleep() or jJoin()") ;
	jsize nSize = (*pEnv)->GetArrayLength(pEnv,aRequest) ;
	jbyte *pData ;
	jbyteArray aOut ;
	char *pCopy ;
	pData = (*pEnv)->GetByteArrayElements(pEnv,aRequest,NULL);
	pCopy = (char *) malloc(nSize > 0 ? nSize : 1);
	memcpy(pCopy,pData,nSize);
	(*pEnv)->ReleaseByteArrayElements(pEnv,aRequest,pData,JNI_ABORT);
	if ( JV_CURRENT_THREAD() == g_nRingThread ) {
		if ( (! g_pVM) || (g_nDepth == 0) ) {
			jv_setresult(cNoRing,nNoRing);
		} else {
			jv_runring(pCopy,(int) nSize);
		}
		free(pCopy);
		aOut = (*pEnv)->NewByteArray(pEnv,g_nCallbackResultSize);
		if ( aOut && g_nCallbackResultSize > 0 ) {
			(*pEnv)->SetByteArrayRegion(pEnv,aOut,0,g_nCallbackResultSize,(const jbyte *) g_pCallbackResult);
		}
		return aOut ;
	} else {
		JvQueued *pItem = (JvQueued *) calloc(1,sizeof(JvQueued)) ;
		unsigned long nWaited = 0 ;
		g_nInCallback++ ;
		g_nCallbackThreads = 1 ;
		const char *pResult ;
		int nResultSize ;
		pItem->pRequest = pCopy ;
		pItem->nRequestSize = (int) nSize ;
		if ( nSize > 0 && pCopy[0] == '!' ) {
			/* an event without an answer: queue it and go on */
			static char cNone[] = "z0:" ;
			memmove(pCopy,pCopy + 1,nSize - 1);
			pItem->nRequestSize = (int) nSize - 1 ;
			pItem->nAsync = 1 ;
			JV_LOCK(&g_oQueueLock);
			if ( g_pQueueTail ) { g_pQueueTail->pNext = pItem ; } else { g_pQueueHead = pItem ; }
			g_pQueueTail = pItem ;
			g_nQueueReady = 1 ;
			JV_COND_BROADCAST(&g_oQueueCond);
			JV_UNLOCK(&g_oQueueLock);
			aOut = (*pEnv)->NewByteArray(pEnv,3);
			if ( aOut ) { (*pEnv)->SetByteArrayRegion(pEnv,aOut,0,3,(const jbyte *) cNone); }
			g_nInCallback-- ;
			return aOut ;
		}
		JV_LOCK(&g_oQueueLock);
		if ( g_pQueueTail ) { g_pQueueTail->pNext = pItem ; } else { g_pQueueHead = pItem ; }
		g_pQueueTail = pItem ;
		g_nQueueReady = 1 ;
		JV_COND_BROADCAST(&g_oQueueCond);
		while ( ! pItem->nDone && nWaited < g_nCallbackTimeout ) {
			JV_COND_WAIT(&g_oQueueCond,&g_oQueueLock,2);
			nWaited += 2 ;
		}
		if ( ! pItem->nDone ) {
			/* nobody ran it: take the request out of the queue (a request that is running is waited for) */
			JvQueued *pCur = g_pQueueHead, *pPrev = NULL ;
			while ( pCur && pCur != pItem ) { pPrev = pCur ; pCur = pCur->pNext ; }
			if ( pCur ) {
				if ( pPrev ) { pPrev->pNext = pItem->pNext ; } else { g_pQueueHead = pItem->pNext ; }
				if ( g_pQueueTail == pItem ) { g_pQueueTail = pPrev ; }
				pItem->nDone = 2 ;
			} else {
				while ( ! pItem->nDone ) { JV_COND_WAIT(&g_oQueueCond,&g_oQueueLock,2); }
			}
		}
		JV_UNLOCK(&g_oQueueLock);
		if ( pItem->nDone == 2 ) { pResult = cTimeout ; nResultSize = nTimeout ; }
		else { pResult = pItem->pResult ; nResultSize = pItem->nResultSize ; }
		aOut = (*pEnv)->NewByteArray(pEnv,nResultSize);
		if ( aOut && nResultSize > 0 ) {
			(*pEnv)->SetByteArrayRegion(pEnv,aOut,0,nResultSize,(const jbyte *) pResult);
		}
		free(pItem->pRequest);
		free(pItem->pResult);
		free(pItem);
		g_nInCallback-- ;
		return aOut ;
	}
}

/* Start the JVM and bind the bridge. Returns 1 on success (also when it was started before); the reason of a failure is in g_cError */
static int jv_start ( const char *cHome, List *pOptions, const char *cJar )
{
	void *pLib ;
	jv_createvm_fn pCreate ;
	JavaVMInitArgs oArgs ;
	JavaVMOption aOpts[32] ;
	char aText[32][JV_PATHSIZE] ;
	char cFolder[JV_PATHSIZE], cBin[JV_PATHSIZE] ;
	int nOpts = 0, x ;
	jint nStatus ;
	JNINativeMethod oNative ;
	jmethodID oMethod ;
	if ( g_nStarted ) { return 1 ; }
	if ( (! cHome || ! cHome[0]) && g_cCfgHome[0] ) { cHome = g_cCfgHome ; }
	if ( ! jv_findhome(cHome,g_cJavaHome,sizeof(g_cJavaHome)) ) {
		JvCat(g_cError,sizeof(g_cError),"Java Error: no JDK was found. Set the JAVA_HOME environment variable to the folder of a JDK (for example C:\\PL\\Java\\jdk-25) or call jStart(cJavaHome) first",NULL);
		return 0 ;
	}
	if ( cJar && cJar[0] ) {
		JvCat(g_cJar,sizeof(g_cJar),cJar,NULL);
	} else {
		jv_ownfolder(cFolder,sizeof(cFolder));
		JvCat(g_cJar,sizeof(g_cJar),cFolder,"ringjava.jar",NULL);
	}
	if ( ! JvFileExists(g_cJar) ) {
		JvCat(g_cError,sizeof(g_cError),"Java Error: the bridge was not found: ",g_cJar,NULL);
		return 0 ;
	}
	JvCat(g_cJvmLib,sizeof(g_cJvmLib),g_cJavaHome,JV_PATHSEP,JV_LIBREL,NULL);
#ifdef _WIN32
	JvCat(cBin,sizeof(cBin),g_cJavaHome,"\\bin",NULL);
	SetDllDirectoryA(cBin);
#endif
	pLib = JV_OPEN(g_cJvmLib);
	if ( ! pLib ) {
		JvCat(g_cError,sizeof(g_cError),"Java Error: can't load the JVM library: ",g_cJvmLib,NULL);
		return 0 ;
	}
	pCreate = (jv_createvm_fn) JV_SYM(pLib,"JNI_CreateJavaVM");
	if ( ! pCreate ) {
		JvCat(g_cError,sizeof(g_cError),"Java Error: JNI_CreateJavaVM was not found in ",g_cJvmLib,NULL);
		return 0 ;
	}
	/* options: the class path of the bridge, the quiet signal handling that is right for an embedded JVM, UTF-8 text, then the options of the program */
	JvCat(aText[nOpts],JV_PATHSIZE,"-Djava.class.path=",g_cJar,NULL); aOpts[nOpts].optionString = aText[nOpts]; nOpts++ ;
	JvCat(aText[nOpts],JV_PATHSIZE,"-Xrs",NULL); aOpts[nOpts].optionString = aText[nOpts]; nOpts++ ;
	JvCat(aText[nOpts],JV_PATHSIZE,"-Dfile.encoding=UTF-8",NULL); aOpts[nOpts].optionString = aText[nOpts]; nOpts++ ;
	JvCat(aText[nOpts],JV_PATHSIZE,"-Dstdout.encoding=UTF-8",NULL); aOpts[nOpts].optionString = aText[nOpts]; nOpts++ ;
	JvCat(aText[nOpts],JV_PATHSIZE,"-Dstderr.encoding=UTF-8",NULL); aOpts[nOpts].optionString = aText[nOpts]; nOpts++ ;
	JvCat(aText[nOpts],JV_PATHSIZE,"--enable-native-access=ALL-UNNAMED",NULL); aOpts[nOpts].optionString = aText[nOpts]; nOpts++ ;   /* jars with native libraries (SQLite, JavaFX) */
	for ( x = 0 ; x < g_nCfgOpts && nOpts < 32 ; x++ ) {
		JvCat(aText[nOpts],JV_PATHSIZE,g_aCfgOpts[x],NULL);
		aOpts[nOpts].optionString = aText[nOpts] ;
		nOpts++ ;
	}
	if ( pOptions ) {
		unsigned int n, nSize = ring_list_getsize(pOptions) ;
		for ( n = 1 ; n <= nSize && nOpts < 32 ; n++ ) {
			if ( ring_list_isstring(pOptions,n) ) {
				JvCat(aText[nOpts],JV_PATHSIZE,ring_list_getstring(pOptions,n),NULL);
				aOpts[nOpts].optionString = aText[nOpts] ;
				nOpts++ ;
			}
		}
	}
	for ( x = 0 ; x < nOpts ; x++ ) { aOpts[x].extraInfo = NULL ; }
	oArgs.version = JNI_VERSION_10 ;
	oArgs.nOptions = nOpts ;
	oArgs.options = aOpts ;
	oArgs.ignoreUnrecognized = JNI_TRUE ;
	nStatus = pCreate(&g_pJVM,(void **) &g_pEnv,&oArgs);
	if ( nStatus != JNI_OK ) {
		sprintf(g_cError,"Java Error: the JVM could not start (JNI error %d). Check the options and that the JDK in %s is a 64 bit JDK like Ring",(int) nStatus,g_cJavaHome);
		return 0 ;
	}
	atexit(jv_atexit);
	g_oBridge = (*g_pEnv)->FindClass(g_pEnv,JV_BRIDGE_CLASS);
	if ( ! g_oBridge ) {
		(*g_pEnv)->ExceptionClear(g_pEnv);
		JvCat(g_cError,sizeof(g_cError),"Java Error: the class ringjava.Bridge was not found in ",g_cJar,NULL);
		return 0 ;
	}
	g_oBridge = (jclass) (*g_pEnv)->NewGlobalRef(g_pEnv,g_oBridge);
	oMethod = (*g_pEnv)->GetStaticMethodID(g_pEnv,g_oBridge,"invoke","([B)[B");
	if ( ! oMethod ) {
		(*g_pEnv)->ExceptionClear(g_pEnv);
		JvCat(g_cError,sizeof(g_cError),"Java Error: Bridge.invoke was not found",NULL);
		return 0 ;
	}
	g_oInvoke = oMethod ;
	g_oInvokeGui = (*g_pEnv)->GetStaticMethodID(g_pEnv,g_oBridge,"invokeGui","([B)[B");
	g_oAwait = (*g_pEnv)->GetStaticMethodID(g_pEnv,g_oBridge,"await","(J)[B");
	if ( (! g_oInvokeGui) || (! g_oAwait) ) {
		(*g_pEnv)->ExceptionClear(g_pEnv);
		JvCat(g_cError,sizeof(g_cError),"Java Error: Bridge.invokeGui was not found",NULL);
		return 0 ;
	}
	oNative.name = "ringCallback" ;
	oNative.signature = "([B)[B" ;
	oNative.fnPtr = (void *) jv_callback ;
	if ( (*g_pEnv)->RegisterNatives(g_pEnv,g_oBridge,&oNative,1) != 0 ) {
		(*g_pEnv)->ExceptionClear(g_pEnv);
		JvCat(g_cError,sizeof(g_cError),"Java Error: the callback could not be registered",NULL);
		return 0 ;
	}
	g_nRingThread = JV_CURRENT_THREAD() ;
	JV_LOCK_INIT(&g_oQueueLock);
	JV_COND_INIT(&g_oQueueCond);
	g_nStarted = 1 ;
	return 1 ;
}

static unsigned long jv_serve ( unsigned long nMillis ) ;

/* one request to the bridge: the response is a malloc'd buffer (the caller frees it), or NULL when the bridge could not answer */
static unsigned char *jv_invoke ( const unsigned char *pRequest, int nSize, int *pOutSize )
{
	jbyteArray aReq, aResp ;
	jsize nOut ;
	unsigned char *pOut ;
	*pOutSize = 0 ;
	fflush(stdout);
	aReq = (*g_pEnv)->NewByteArray(g_pEnv,nSize);
	if ( ! aReq ) { (*g_pEnv)->ExceptionClear(g_pEnv); return NULL ; }
	(*g_pEnv)->SetByteArrayRegion(g_pEnv,aReq,0,nSize,(const jbyte *) pRequest);
	g_nDepth++ ;
	if ( g_nGui && g_nServing == 0 ) {
		/* the call runs on the event thread; this thread runs the callbacks of that thread until the answer is ready */
		long long nTicket ;
		char cTicket[40] ;
		jsize nT ;
		aResp = (jbyteArray) (*g_pEnv)->CallStaticObjectMethod(g_pEnv,g_oBridge,g_oInvokeGui,aReq);
		cTicket[0] = 0 ;
		if ( aResp && ! (*g_pEnv)->ExceptionCheck(g_pEnv) ) {
			/* a ticket ("p<id>"): the call runs on the event thread. Any other answer is the result itself (the call ran here: it can not touch a window) */
			nT = (*g_pEnv)->GetArrayLength(g_pEnv,aResp);
			if ( nT > 0 ) { (*g_pEnv)->GetByteArrayRegion(g_pEnv,aResp,0,1,(jbyte *) cTicket); }
			if ( cTicket[0] != 'p' ) { goto answered ; }
			nT = (*g_pEnv)->GetArrayLength(g_pEnv,aResp);
			if ( nT > 39 ) { nT = 39 ; }
			(*g_pEnv)->GetByteArrayRegion(g_pEnv,aResp,0,nT,(jbyte *) cTicket);
			cTicket[nT] = 0 ;
			(*g_pEnv)->DeleteLocalRef(g_pEnv,aResp);
			nTicket = atoll(cTicket + 1);
			for ( ;; ) {
				jv_serve(0);
				aResp = (jbyteArray) (*g_pEnv)->CallStaticObjectMethod(g_pEnv,g_oBridge,g_oAwait,(jlong) nTicket);
				if ( aResp || (*g_pEnv)->ExceptionCheck(g_pEnv) ) { jv_serve(0); break ; }
			}
		}
		answered: ;
	} else {
		aResp = (jbyteArray) (*g_pEnv)->CallStaticObjectMethod(g_pEnv,g_oBridge,g_oInvoke,aReq);
	}
	g_nDepth-- ;
	(*g_pEnv)->DeleteLocalRef(g_pEnv,aReq);
	if ( (*g_pEnv)->ExceptionCheck(g_pEnv) ) {
		(*g_pEnv)->ExceptionDescribe(g_pEnv);
		(*g_pEnv)->ExceptionClear(g_pEnv);
		return NULL ;
	}
	if ( ! aResp ) { return NULL ; }
	nOut = (*g_pEnv)->GetArrayLength(g_pEnv,aResp);
	pOut = (unsigned char *) malloc(nOut > 0 ? nOut : 1);
	if ( pOut && nOut > 0 ) {
		(*g_pEnv)->GetByteArrayRegion(g_pEnv,aResp,0,nOut,(jbyte *) pOut);
	}
	(*g_pEnv)->DeleteLocalRef(g_pEnv,aResp);
	*pOutSize = pOut ? (int) nOut : 0 ;
	return pOut ;
}

/* ---------------------------------------------------------------- guards */

typedef struct { double nHandle ; } JvGuard ;
static double *g_aPending = NULL ;
static int g_nPending = 0 ;
static int g_nPendingCapacity = 0 ;
#define JV_FLUSH_AT 64

/* The default object of a class (new X without parentheses, and the object that new X(values) replaces) is not made at once: its number is chosen here, the
   request that makes it travels in front of the next request, and the object that is dropped before that is never made at all. */
#define JV_DEFER_MAX 256
static double g_aDeferId[JV_DEFER_MAX] ;
static char *g_aDeferClass[JV_DEFER_MAX] ;
static int g_nDefer = 0 ;
static double g_nNextLocal = 100000000000000.0 ;      /* 1e14: the numbers of Java are small, there is no clash (and it travels as a whole number: below 1e15) */
static void jv_flushpending ( void ) ;

/* the object of this number was not made yet: forget it (1), or it was made already (0) */
static int jv_cancel ( double nHandle )
{
	int x, y ;
	for ( x = g_nDefer - 1 ; x >= 0 ; x-- ) {
		if ( g_aDeferId[x] == nHandle ) {
			free(g_aDeferClass[x]);
			for ( y = x ; y < g_nDefer - 1 ; y++ ) { g_aDeferId[y] = g_aDeferId[y + 1] ; g_aDeferClass[y] = g_aDeferClass[y + 1] ; }
			g_nDefer-- ;
			return 1 ;
		}
	}
	return 0 ;
}

/* add the requests of the deferred objects to a request, as the first item: "number|class" lines */
static int jv_addcreations ( JvBuf *b )
{
	JvBuf oData ;
	int x, nOk ;
	char cNumber[40] ;
	if ( g_nDefer == 0 ) { return 1 ; }
	jvbuf_init(&oData);
	for ( x = 0 ; x < g_nDefer ; x++ ) {
		sprintf(cNumber,"%.0f|",g_aDeferId[x]);
		jvbuf_add(&oData,cNumber,strlen(cNumber));
		jvbuf_add(&oData,g_aDeferClass[x],strlen(g_aDeferClass[x]));
		jvbuf_add(&oData,"\n",1);
		free(g_aDeferClass[x]);
	}
	g_nDefer = 0 ;
	nOk = jvbuf_item(b,'D',oData.p ? oData.p : "",oData.nSize) ;
	jvbuf_free(&oData);
	return nOk ;
}

static void ringjava_freeguard ( void *pState, void *pPointer )
{
	JvGuard *pGuard = (JvGuard *) pPointer ;
	if ( pGuard->nHandle > 0 && ! jv_cancel(pGuard->nHandle) ) {
		if ( g_nPending == g_nPendingCapacity ) {
			int nCapacity = g_nPendingCapacity ? g_nPendingCapacity * 2 : 256 ;
			double *pNew = (double *) realloc(g_aPending,nCapacity * sizeof(double));
			if ( pNew ) { g_aPending = pNew ; g_nPendingCapacity = nCapacity ; }
		}
		if ( g_nPending < g_nPendingCapacity ) { g_aPending[g_nPending++] = pGuard->nHandle ; }
	}
	free(pGuard);
}

/* Send the queued handles to the bridge in one request and empty the queue */
static void jv_flushpending ( void )
{
	JvBuf oReq ;
	unsigned char *pOut ;
	int nOutSize = 0, x ;
	if ( ( g_nPending == 0 && g_nDefer == 0 ) || ! g_nStarted ) { return ; }
	jvbuf_init(&oReq);
	jv_addcreations(&oReq);
	jvbuf_item(&oReq,'s',"release",7);
	for ( x = 0 ; x < g_nPending ; x++ ) { jvbuf_number(&oReq,g_aPending[x]); }
	g_nPending = 0 ;
	pOut = jv_invoke((const unsigned char *) oReq.p,(int) oReq.nSize,&nOutSize);
	free(pOut);
	jvbuf_free(&oReq);
}

/* ---------------------------------------------------------------- Ring functions */

RING_FUNC(ring_java_start)
{
	const char *cHome = "", *cJar = "" ;
	List *pOptions = NULL ;
	if ( RING_API_PARACOUNT > 3 ) { RING_API_ERROR(RING_API_BADPARACOUNT); return ; }
	if ( RING_API_PARACOUNT >= 1 ) {
		if ( ! RING_API_ISSTRING(1) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
		cHome = RING_API_GETSTRING(1);
	}
	if ( RING_API_PARACOUNT >= 2 ) {
		if ( ! RING_API_ISLIST(2) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
		pOptions = RING_API_GETLIST(2);
	}
	if ( RING_API_PARACOUNT >= 3 ) {
		if ( ! RING_API_ISSTRING(3) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
		cJar = RING_API_GETSTRING(3);
	}
	if ( g_nStarted ) { RING_API_RETNUMBER(1); return ; }
	if ( ! jv_start(cHome,pOptions,cJar) ) { RING_API_ERROR(g_cError); return ; }
	RING_API_RETNUMBER(1);
}

/* java_configure(cJavaHome, aOptions): the JDK folder and the JVM options to use when the JVM starts (it starts at the first call, or by java_start) */
RING_FUNC(ring_java_configure)
{
	List *pOptions ;
	unsigned int n, nSize ;
	if ( RING_API_PARACOUNT != 2 ) { RING_API_ERROR(RING_API_BADPARACOUNT); return ; }
	if ( ! RING_API_ISSTRING(1) || ! RING_API_ISLIST(2) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
	if ( g_nStarted ) { RING_API_ERROR("Java Error: the JVM was started already: set the JDK folder and the options before the first Java call"); return ; }
	JvCat(g_cCfgHome,sizeof(g_cCfgHome),RING_API_GETSTRING(1),NULL);
	pOptions = RING_API_GETLIST(2);
	g_nCfgOpts = 0 ;
	nSize = ring_list_getsize(pOptions);
	for ( n = 1 ; n <= nSize && g_nCfgOpts < 16 ; n++ ) {
		if ( ring_list_isstring(pOptions,n) ) {
			JvCat(g_aCfgOpts[g_nCfgOpts++],JV_PATHSIZE,ring_list_getstring(pOptions,n),NULL);
		}
	}
	RING_API_RETNUMBER(1);
}

RING_FUNC(ring_java_started)
{
	RING_API_RETNUMBER(g_nStarted);
}

RING_FUNC(ring_java_info)
{
	List *pList = RING_API_NEWLIST ;
	ring_list_addstring(pList,g_cJavaHome);
	ring_list_addstring(pList,g_cJvmLib);
	ring_list_addstring(pList,g_cJar);
	RING_API_RETLISTBYREF(pList);
}

RING_FUNC(ring_java_invoke)
{
	unsigned char *pOut ;
	int nOutSize = 0 ;
	if ( RING_API_PARACOUNT != 1 ) { RING_API_ERROR(RING_API_MISS1PARA); return ; }
	if ( ! RING_API_ISSTRING(1) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
	if ( ! g_nStarted ) { RING_API_ERROR("Java Error: the JVM is not started"); return ; }
	g_pVM = pPointer ;
	jv_flushpending();
	pOut = jv_invoke((const unsigned char *) RING_API_GETSTRING(1),(int) RING_API_GETSTRINGSIZE(1),&nOutSize);
	if ( ! pOut ) { RING_API_ERROR("Java Error: the bridge returned no response"); return ; }
	RING_API_RETSTRING2((const char *) pOut,nOutSize);
	free(pOut);
}

/* read one item of the buffer starting at *pPos: tag, data pointer, data length. Returns 0 at a malformed item */
static int jv_readitem ( const unsigned char *p, int nSize, int *pPos, char *pTag, const unsigned char **pData, int *pLen )
{
	int nPos = *pPos, nLen = 0 ;
	if ( nPos >= nSize ) { return 0 ; }
	*pTag = (char) p[nPos++] ;
	while ( nPos < nSize && p[nPos] >= '0' && p[nPos] <= '9' ) { nLen = nLen * 10 + (p[nPos] - '0') ; nPos++ ; }
	if ( nPos >= nSize || p[nPos] != ':' ) { return 0 ; }
	nPos++ ;
	if ( nPos + nLen > nSize ) { return 0 ; }
	*pData = p + nPos ;
	*pLen = nLen ;
	*pPos = nPos + nLen ;
	return 1 ;
}

static double jv_num ( const unsigned char *pData, int nLen )
{
	char cNum[64] ;
	if ( nLen > 60 ) { nLen = 60 ; }
	memcpy(cNum,pData,nLen);
	cNum[nLen] = 0 ;
	return strtod(cNum,NULL) ;
}

static double jv_double8 ( const unsigned char *pData )
{
	double n ;
	memcpy(&n,pData,8);
	return n ;
}

/* add the objects marker list: [ "\x01", handle, class ] */
static void jv_addobject ( List *pParent, const unsigned char *pData, int nLen )
{
	List *pSub = ring_list_newlist(pParent) ;
	int nBar = 0 ;
	while ( nBar < nLen && pData[nBar] != '|' ) { nBar++ ; }
	ring_list_addstring2(pSub,"\x01",1);
	ring_list_adddouble(pSub,jv_num(pData,nBar));
	if ( nBar < nLen ) { ring_list_addstring2(pSub,(const char *) pData + nBar + 1,nLen - nBar - 1); }
	else { ring_list_addstring(pSub,""); }
	g_nLastObjects = 1 ;
}

static void jv_addnull ( List *pParent )
{
	List *pSub = ring_list_newlist(pParent) ;
	g_nLastObjects = 1 ;
	ring_list_addstring2(pSub,"\x01",1);
	ring_list_adddouble(pSub,0);
	ring_list_addstring(pSub,"");
}

/* the items inside a list item, added to pList */
static int jv_fillist ( List *pList, const unsigned char *p, int nSize )
{
	int nPos = 0, nLen ;
	char cTag ;
	const unsigned char *pData ;
	while ( nPos < nSize ) {
		if ( ! jv_readitem(p,nSize,&nPos,&cTag,&pData,&nLen) ) { return 0 ; }
		switch ( cTag ) {
			case 's': ring_list_addstring2(pList,(const char *) pData,nLen); break ;
			case 'n': ring_list_adddouble(pList,jv_num(pData,nLen)); break ;
			case 'd': ring_list_adddouble(pList,jv_double8(pData)); break ;
			case 'z': jv_addnull(pList); break ;
			case 'o': jv_addobject(pList,pData,nLen); break ;
			case 'l': { List *pSub = ring_list_newlist(pList) ; if ( ! jv_fillist(pSub,pData,nLen) ) { return 0 ; } break ; }
			default: return 0 ;
		}
	}
	return 1 ;
}

/* The answer of a request (one item) as the value of the Ring function that is running: pOut is freed here */
static void jv_answer ( void *pPointer, unsigned char *pOut, int nOutSize )
{
	int nPos = 0, nLen ;
	char cTag ;
	const unsigned char *pData ;
	g_nLastObjects = 0 ;
	if ( ! jv_readitem(pOut,nOutSize,&nPos,&cTag,&pData,&nLen) ) {
		free(pOut);
		RING_API_ERROR("Java Error: the answer of the bridge is not valid");
		return ;
	}
	switch ( cTag ) {
		case 's': RING_API_RETSTRING2((const char *) pData,nLen); break ;
		case 'n': RING_API_RETNUMBER(jv_num(pData,nLen)); break ;
		case 'd': RING_API_RETNUMBER(jv_double8(pData)); break ;
		case 'z': {
			List *pList = RING_API_NEWLIST ;
			g_nLastObjects = 1 ;
			ring_list_addstring2(pList,"\x01",1);
			ring_list_adddouble(pList,0);
			ring_list_addstring(pList,"");
			RING_API_RETLISTBYREF(pList);
			break ;
		}
		case 'o': {
			List *pList = RING_API_NEWLIST ;
			int nBar = 0 ;
			while ( nBar < nLen && pData[nBar] != '|' ) { nBar++ ; }
			ring_list_addstring2(pList,"\x01",1);
			ring_list_adddouble(pList,jv_num(pData,nBar));
			if ( nBar < nLen ) { ring_list_addstring2(pList,(const char *) pData + nBar + 1,nLen - nBar - 1); }
			else { ring_list_addstring(pList,""); }
			g_nLastObjects = 1 ;
			RING_API_RETLISTBYREF(pList);
			break ;
		}
		case 'l': {
			List *pList = RING_API_NEWLIST ;
			if ( ! jv_fillist(pList,pData,nLen) ) {
				free(pOut);
				RING_API_ERROR("Java Error: the list of the bridge is not valid");
				return ;
			}
			RING_API_RETLISTBYREF(pList);
			break ;
		}
		case 'e': {
			/* "exception class|message|stack": a Ring error that try/catch can read */
			static char cError[8192] ;
			const char *pBar1 = NULL, *pBar2 = NULL ;
			int x ;
			for ( x = 0 ; x < nLen ; x++ ) {
				if ( pData[x] == '|' ) { if ( ! pBar1 ) { pBar1 = (const char *) pData + x ; } else { pBar2 = (const char *) pData + x ; break ; } }
			}
			if ( pBar1 && pBar2 ) {
				int nClass = (int) (pBar1 - (const char *) pData), nMsg = (int) (pBar2 - pBar1 - 1), nStack = nLen - (int) (pBar2 - (const char *) pData) - 1 ;
				if ( nClass > 300 ) { nClass = 300 ; }
				if ( nMsg > 3000 ) { nMsg = 3000 ; }
				if ( nStack > 3000 ) { nStack = 3000 ; }
				sprintf(cError,"Java Exception: %.*s",nClass,(const char *) pData);
				if ( nMsg > 0 ) { sprintf(cError + strlen(cError),": %.*s",nMsg,pBar1 + 1); }
				if ( nStack > 0 ) { sprintf(cError + strlen(cError),"\n%.*s",nStack,pBar2 + 1); }
			} else {
				sprintf(cError,"Java Exception: %.*s",nLen > 6000 ? 6000 : nLen,(const char *) pData);
			}
			free(pOut);
			RING_API_ERROR(cError);
			return ;
		}
		default:
			free(pOut);
			RING_API_ERROR("Java Error: the answer of the bridge has an unknown tag");
			return ;
	}
	free(pOut);
}

/* java_do(cOperation, aArguments) */
RING_FUNC(ring_java_do)
{
	JvBuf oReq ;
	unsigned char *pOut ;
	int nOutSize = 0, nPacked ;
	if ( RING_API_PARACOUNT != 2 ) { RING_API_ERROR(RING_API_BADPARACOUNT); return ; }
	if ( ! RING_API_ISSTRING(1) || ! RING_API_ISLIST(2) || ring_list_isobject(RING_API_GETLIST(2)) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
	if ( ! g_nStarted ) {
		if ( ! jv_start("",NULL,"") ) { RING_API_ERROR(g_cError); return ; }
	}
	g_pVM = pPointer ;
	if ( g_nPending >= JV_FLUSH_AT ) { jv_flushpending(); }
	jvbuf_init(&oReq);
	if ( ! jv_addcreations(&oReq) ) { jvbuf_free(&oReq); RING_API_ERROR(RING_OOM); return ; }
	nPacked = jvbuf_item(&oReq,'s',RING_API_GETSTRING(1),(size_t) RING_API_GETSTRINGSIZE(1)) ;
	if ( nPacked ) { nPacked = jv_packitems(&oReq,RING_API_GETLIST(2)) ; }
	if ( nPacked == 0 ) { jvbuf_free(&oReq); RING_API_ERROR(RING_OOM); return ; }
	if ( nPacked < 0 ) { jvbuf_free(&oReq); RING_API_ERROR("Java Error: Unsupported parameter type (use texts, numbers, lists and Java objects)"); return ; }
	pOut = jv_invoke((const unsigned char *) oReq.p,(int) oReq.nSize,&nOutSize);
	jvbuf_free(&oReq);
	if ( ! pOut ) { RING_API_ERROR("Java Error: the bridge returned no response"); return ; }
	jv_answer(pPointer,pOut,nOutSize);
}

/* java_unpack(cPacked): an answer that was kept as a packed item (or a callback request) as a Ring value */
RING_FUNC(ring_java_unpack)
{
	List *pList ;
	if ( RING_API_PARACOUNT != 1 ) { RING_API_ERROR(RING_API_MISS1PARA); return ; }
	if ( ! RING_API_ISSTRING(1) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
	pList = RING_API_NEWLIST ;
	g_nLastObjects = 0 ;
	if ( ! jv_fillist(pList,(const unsigned char *) RING_API_GETSTRING(1),(int) RING_API_GETSTRINGSIZE(1)) ) {
		RING_API_ERROR("Java Error: the packed items are not valid");
		return ;
	}
	RING_API_RETLISTBYREF(pList);
}

RING_FUNC(ring_java_lastobjects)
{
	RING_API_RETNUMBER(g_nLastObjects);
}

RING_FUNC(ring_java_isnamed)
{
	List *pList ;
	unsigned int x, nSize ;
	if ( RING_API_PARACOUNT != 1 ) { RING_API_ERROR(RING_API_MISS1PARA); return ; }
	if ( ! RING_API_ISLIST(1) ) { RING_API_RETNUMBER(0); return ; }
	pList = RING_API_GETLIST(1);
	if ( ring_list_isobject(pList) ) { RING_API_RETNUMBER(0); return ; }
	nSize = ring_list_getsize(pList);
	if ( nSize == 0 ) { RING_API_RETNUMBER(0); return ; }
	for ( x = 1 ; x <= nSize ; x++ ) {
		List *pPair ;
		if ( ! ring_list_islist(pList,x) ) { RING_API_RETNUMBER(0); return ; }
		pPair = ring_list_getlist(pList,x);
		if ( ring_list_getsize(pPair) != 2 || ! ring_list_isstring(pPair,1) ) { RING_API_RETNUMBER(0); return ; }
	}
	RING_API_RETNUMBER(1);
}

/* guards */
RING_FUNC(ring_java_guard)
{
	JvGuard *pGuard ;
	if ( RING_API_PARACOUNT != 1 ) { RING_API_ERROR(RING_API_MISS1PARA); return ; }
	if ( ! RING_API_ISNUMBER(1) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
	pGuard = (JvGuard *) malloc(sizeof(JvGuard));
	if ( ! pGuard ) { RING_API_ERROR(RING_OOM); return ; }
	pGuard->nHandle = RING_API_GETNUMBER(1) ;
	RING_API_RETMANAGEDCPOINTER(pGuard,"java_guard",ringjava_freeguard);
}

RING_FUNC(ring_java_unguard)
{
	JvGuard *pGuard ;
	if ( RING_API_PARACOUNT != 1 ) { RING_API_ERROR(RING_API_MISS1PARA); return ; }
	if ( ! RING_API_ISCPOINTER(1) ) { return ; }
	pGuard = (JvGuard *) RING_API_GETCPOINTER(1,"java_guard");
	if ( pGuard ) { pGuard->nHandle = 0 ; }
}

/* java_defer(cClass): the number of a Java object of the class that will be made with the next request (the object is its default one: new X without values) */
RING_FUNC(ring_java_defer)
{
	char *pClass ;
	if ( RING_API_PARACOUNT != 1 ) { RING_API_ERROR(RING_API_MISS1PARA); return ; }
	if ( ! RING_API_ISSTRING(1) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
	if ( g_nDefer >= JV_DEFER_MAX ) {
		g_pVM = pPointer ;
		if ( ! g_nStarted ) { if ( ! jv_start("",NULL,"") ) { RING_API_ERROR(g_cError); return ; } }
		jv_flushpending();
	}
	pClass = (char *) malloc((size_t) RING_API_GETSTRINGSIZE(1) + 1);
	if ( ! pClass ) { RING_API_ERROR(RING_OOM); return ; }
	memcpy(pClass,RING_API_GETSTRING(1),(size_t) RING_API_GETSTRINGSIZE(1));
	pClass[RING_API_GETSTRINGSIZE(1)] = 0 ;
	g_nNextLocal += 1 ;
	g_aDeferId[g_nDefer] = g_nNextLocal ;
	g_aDeferClass[g_nDefer] = pClass ;
	g_nDefer++ ;
	RING_API_RETNUMBER(g_nNextLocal);
}

/* java_later(nHandle): the handle is released with the next group of handles (no request now) */
RING_FUNC(ring_java_later)
{
	if ( RING_API_PARACOUNT != 1 ) { RING_API_ERROR(RING_API_MISS1PARA); return ; }
	if ( ! RING_API_ISNUMBER(1) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
	if ( RING_API_GETNUMBER(1) > 0 && ! jv_cancel(RING_API_GETNUMBER(1)) ) {
		if ( g_nPending == g_nPendingCapacity ) {
			int nCapacity = g_nPendingCapacity ? g_nPendingCapacity * 2 : 256 ;
			double *pNew = (double *) realloc(g_aPending,nCapacity * sizeof(double));
			if ( pNew ) { g_aPending = pNew ; g_nPendingCapacity = nCapacity ; }
		}
		if ( g_nPending < g_nPendingCapacity ) { g_aPending[g_nPending++] = RING_API_GETNUMBER(1) ; }
	}
}

RING_FUNC(ring_java_pending)
{
	RING_API_RETNUMBER(g_nPending);
}

RING_FUNC(ring_java_flush)
{
	g_pVM = pPointer ;
	jv_flushpending();
}

/* java_pump(nMillis): run the callbacks that other threads of Java asked for; waits up to nMillis for one (0: only what is waiting). Gives the
   number of callbacks that ran. A program that waits for threads or for a window calls it in a loop (see jPump and jWait). */
/* Run the callbacks that other threads of Java asked for. nMillis > 0: wait that long for the first one when there is none. Gives the number that ran. */
static unsigned long jv_serve ( unsigned long nMillis )
{
	unsigned long nRan = 0 ;
	for ( ;; ) {
		JvQueued *pItem ;
		JV_LOCK(&g_oQueueLock);
		if ( ! g_pQueueHead && nMillis > 0 && nRan == 0 ) {
			unsigned long nSlept = 0 ;
			while ( ! g_pQueueHead && nSlept < nMillis ) {
				JV_COND_WAIT(&g_oQueueCond,&g_oQueueLock,2);
				nSlept += 2 ;
			}
		}
		pItem = g_pQueueHead ;
		if ( pItem ) {
			g_pQueueHead = pItem->pNext ;
			if ( ! g_pQueueHead ) { g_pQueueTail = NULL ; }
			pItem->pNext = NULL ;
		}
		JV_UNLOCK(&g_oQueueLock);
		if ( ! pItem ) { break ; }
		g_nDepth++ ;
		if ( ! pItem->nAsync ) { g_nServing++ ; }  /* only a callback the UI thread waits for runs Ring calls directly; an event is async, its Ring calls go to the UI thread */
		jv_runring(pItem->pRequest,pItem->nRequestSize);
		if ( ! pItem->nAsync ) { g_nServing-- ; }
		g_nDepth-- ;
		if ( pItem->nAsync ) {
			if ( g_nCallbackResultSize > 0 && g_pCallbackResult[0] == 'e' ) {
				fprintf(stderr,"Ring callback error: %.*s\n",g_nCallbackResultSize,g_pCallbackResult);
			}
			free(pItem->pRequest);
			free(pItem);
			nRan++ ;
			continue ;
		}
		pItem->pResult = (char *) malloc(g_nCallbackResultSize > 0 ? g_nCallbackResultSize : 1);
		if ( pItem->pResult && g_nCallbackResultSize > 0 ) { memcpy(pItem->pResult,g_pCallbackResult,g_nCallbackResultSize); }
		pItem->nResultSize = pItem->pResult ? g_nCallbackResultSize : 0 ;
		JV_LOCK(&g_oQueueLock);
		pItem->nDone = 1 ;
		JV_COND_BROADCAST(&g_oQueueCond);
		JV_UNLOCK(&g_oQueueLock);
		nRan++ ;
	}
	return nRan ;
}

/* java_now(): the time in milliseconds that has passed (wall clock, from any start). The Ring function clock() is the time of the processor on Linux and
   macOS, which does not move while the program waits. */
RING_FUNC(ring_java_now)
{
#ifdef _WIN32
	LARGE_INTEGER nFreq, nCount ;
	QueryPerformanceFrequency(&nFreq);
	QueryPerformanceCounter(&nCount);
	RING_API_RETNUMBER((double) nCount.QuadPart * 1000.0 / (double) nFreq.QuadPart);
#else
	struct timespec oTime ;
	clock_gettime(CLOCK_MONOTONIC,&oTime);
	RING_API_RETNUMBER((double) oTime.tv_sec * 1000.0 + (double) oTime.tv_nsec / 1000000.0);
#endif
}

RING_FUNC(ring_java_pump)
{
	unsigned long nMillis ;
	if ( RING_API_PARACOUNT != 1 ) { RING_API_ERROR(RING_API_MISS1PARA); return ; }
	if ( ! RING_API_ISNUMBER(1) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
	if ( ! g_nStarted ) { RING_API_RETNUMBER(0); return ; }
	nMillis = (unsigned long) RING_API_GETNUMBER(1) ;
	g_pVM = pPointer ;
	jv_flushpending();
	RING_API_RETNUMBER((double) jv_serve(nMillis));
}

/* java_gui(nFlag): 1 = every call of Ring to Java runs on the event thread of Swing/AWT, and the Ring thread runs the callbacks while it waits */
RING_FUNC(ring_java_gui)
{
	if ( RING_API_PARACOUNT != 1 ) { RING_API_ERROR(RING_API_MISS1PARA); return ; }
	if ( ! RING_API_ISNUMBER(1) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
	g_pVM = pPointer ;
	g_nGui = ((int) RING_API_GETNUMBER(1)) != 0 ;
	RING_API_RETNUMBER(g_nGui);
}

/* java_calltimeout(nMillis): how long a thread of Java waits for the Ring program to run its callback */
RING_FUNC(ring_java_calltimeout)
{
	if ( RING_API_PARACOUNT != 1 ) { RING_API_ERROR(RING_API_MISS1PARA); return ; }
	if ( ! RING_API_ISNUMBER(1) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
	g_nCallbackTimeout = (unsigned long) RING_API_GETNUMBER(1) ;
	RING_API_RETNUMBER(1);
}

/* callbacks */
RING_FUNC(ring_java_callbackrequest)
{
	if ( g_pCallbackRequest ) {
		RING_API_RETSTRING2(g_pCallbackRequest,g_nCallbackRequestSize);
	} else {
		RING_API_RETSTRING("");
	}
}

RING_FUNC(ring_java_callbackresult)
{
	if ( RING_API_PARACOUNT != 1 ) { RING_API_ERROR(RING_API_MISS1PARA); return ; }
	if ( ! RING_API_ISSTRING(1) ) { RING_API_ERROR(RING_API_BADPARATYPE); return ; }
	jv_setresult(RING_API_GETSTRING(1),(int) RING_API_GETSTRINGSIZE(1));
}

RING_LIBINIT
{
#ifdef _WIN32
	/* keep this library loaded until the process ends: a Java thread can still be returning from a callback when Ring closes its libraries */
	{ HMODULE hPin = NULL ; GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_PIN,(LPCSTR) &jv_ownfolder,&hPin) ; }
#endif
	RING_API_REGISTER("java_start",ring_java_start);
	RING_API_REGISTER("java_configure",ring_java_configure);
	RING_API_REGISTER("java_started",ring_java_started);
	RING_API_REGISTER("java_info",ring_java_info);
	RING_API_REGISTER("java_invoke",ring_java_invoke);
	RING_API_REGISTER("java_do",ring_java_do);
	RING_API_REGISTER("java_unpack",ring_java_unpack);
	RING_API_REGISTER("java_lastobjects",ring_java_lastobjects);
	RING_API_REGISTER("java_isnamed",ring_java_isnamed);
	RING_API_REGISTER("java_now",ring_java_now);
	RING_API_REGISTER("java_gui",ring_java_gui);
	RING_API_REGISTER("java_guard",ring_java_guard);
	RING_API_REGISTER("java_unguard",ring_java_unguard);
	RING_API_REGISTER("java_later",ring_java_later);
	RING_API_REGISTER("java_defer",ring_java_defer);
	RING_API_REGISTER("java_pending",ring_java_pending);
	RING_API_REGISTER("java_flush",ring_java_flush);
	RING_API_REGISTER("java_pump",ring_java_pump);
	RING_API_REGISTER("java_calltimeout",ring_java_calltimeout);
	RING_API_REGISTER("java_callbackrequest",ring_java_callbackrequest);
	RING_API_REGISTER("java_callbackresult",ring_java_callbackresult);
}
