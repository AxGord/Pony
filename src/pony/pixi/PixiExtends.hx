package pony.pixi;

import pixi.core.display.Container;
import pixi.core.math.Point;
import pixi.core.math.shapes.Rectangle;
import pixi.core.sprites.Sprite;
import pixi.core.text.DefaultStyle;
import pixi.core.text.Text;
import pixi.core.textures.Texture;
import pixi.extras.BitmapText;
import pixi.filters.blur.BlurFilter;
import pixi.filters.colormatrix.ColorMatrixFilter;
import pony.geom.Rect;

/**
 * PixijsExtendsTexture
 * @author AxGord <axgord@gmail.com>
 */
class PixiExtendsTexture {

	public static function loaded(t: Texture, f: Void -> Void): Void {
		if (t.baseTexture.hasLoaded)
			f();
		else
			t.baseTexture.once('loaded', function(_) f());
	}

}

/**
 * PixijsExtendsText
 * @author AxGord <axgord@gmail.com>
 */
class PixiExtendsText {

	public static function glow(t: Text, blur: Int = 10, ?color: Null<UInt>): Text {
		final f: BlurFilter = new BlurFilter();
		f.blur = blur;
		final s: Null<DefaultStyle> = Reflect.copy(t.style);
		if (color != null) s.fill = color;
		final ct: Text = new Text(t.text, s);
		ct.x = t.x;
		ct.y = t.y;
		ct.filters = [f];
		return ct;
	}

}

/**
 * PixijsExtendsBitmapText
 * @author AxGord <axgord@gmail.com>
 */
class PixiExtendsBitmapText {

	public static function glow(t: BitmapText, style: BitmapTextStyle, blur: Int = 10, ?color: Null<UInt>): BitmapText {
		final f: BlurFilter = new BlurFilter();
		f.blur = blur;
		final s: BitmapTextStyle = Reflect.copy(style);
		if (color != null) s.tint = color;
		final ct: BitmapText = new BitmapText(t.text, s);
		ct.x = t.x;
		ct.y = t.y;
		ct.filters = [f];
		return ct;
	}

}

/**
 * PixijsExtends
 * @author AxGord <axgord@gmail.com>
 */
@SuppressWarnings('checkstyle:MagicNumber')
class PixiExtends {

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function loaded(s: Sprite, f: Void -> Void): Void {
		PixiExtendsTexture.loaded(s.texture, f);
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function darkness(c: ColorMatrixFilter, v: Float): Void {
		c.matrix = [v, 0, 0, 0, 0, 0, v, 0, 0, 0, 0, 0, v, 0, 0, 1];
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function darknessFilter(v: Float): ColorMatrixFilter {
		final c: ColorMatrixFilter = new ColorMatrixFilter();
		darkness(c, v);
		return c;
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function brightnessFilter(v: Float): ColorMatrixFilter {
		final c: ColorMatrixFilter = new ColorMatrixFilter();
		c.brightness(v, true);
		return c;
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function blurFilter(): BlurFilter {
		final b: BlurFilter = new BlurFilter();
		b.passes = 3;
		return b;
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function flipX(o: Sprite): Void o.scale.x = -o.scale.x;

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function flipY(o: Sprite): Void o.scale.y = -o.scale.y;

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function flipXpos(o: Sprite): Void o.x += o.width;

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function flipYpos(o: Sprite): Void o.y += o.height;

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function setFilterArea(o: Sprite, size: Float): Void {
		setFilterAreaXY(o, size, size);
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function setFilterAreaXY(o: Sprite, sx: Float, sy: Float): Void {
		final p: Point = o.toGlobal(new Point());
		o.filterArea = new Rectangle(p.x - sx, p.y - sy, o.width + sx * 2, o.height + sy * 2);
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function getPonyRect(o: Container): Rect<Float> {
		return { x: o.x, y: o.y, width: o.width, height: o.height };
	}

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function pivotCenter(s: Container): Void {
		s.pivot.set(s.width / 2, s.height / 2);
	}

	public static function loadedList(a: Array<Sprite>, f: Void -> Void): Void {
		var i: Int = a.length;
		if (i == 0)
			f();
		else
			for (s in a) loaded(s, () -> if (--i == 0) f());
	}

	public static function childLevel(s: Sprite, lvl: Int): Sprite {
		for (_ in 0...lvl) s = cast s.getChildAt(0);
		return s;
	}

}
