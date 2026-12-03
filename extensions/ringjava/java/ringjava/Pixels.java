package ringjava;

import java.awt.image.BufferedImage;

/** Pictures as bytes: a whole rectangle of pixels in one call (a Ring text of 3 bytes for each pixel: red, green, blue, row after row). */
public final class Pixels {
	private Pixels() { }

	/** Put the pixels of rgb (3 bytes each) into the rectangle x, y, w, h of the image. */
	public static void set(BufferedImage image, int x, int y, int w, int h, byte[] rgb) {
		if (rgb.length < w * h * 3) throw new IllegalArgumentException("Pixels.set: " + rgb.length + " bytes for " + w + " x " + h + " pixels (" + (w * h * 3) + " needed)");
		int[] argb = new int[w * h];
		for (int i = 0, p = 0; i < argb.length; i++, p += 3)
			argb[i] = 0xFF000000 | ((rgb[p] & 255) << 16) | ((rgb[p + 1] & 255) << 8) | (rgb[p + 2] & 255);
		image.setRGB(x, y, w, h, argb, 0, w);
	}

	/** The pixels of the rectangle x, y, w, h as bytes (3 for each pixel: red, green, blue). */
	public static byte[] get(BufferedImage image, int x, int y, int w, int h) {
		int[] argb = image.getRGB(x, y, w, h, null, 0, w);
		byte[] rgb = new byte[w * h * 3];
		for (int i = 0, p = 0; i < argb.length; i++, p += 3) {
			rgb[p] = (byte) (argb[i] >> 16);
			rgb[p + 1] = (byte) (argb[i] >> 8);
			rgb[p + 2] = (byte) argb[i];
		}
		return rgb;
	}
}
