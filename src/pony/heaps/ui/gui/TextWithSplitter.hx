package pony.heaps.ui.gui;

import h2d.Bitmap;
import h2d.Font.FontChar;
import h2d.Object;
import h2d.Text;
import h2d.Tile;
import hxd.Math;
import pony.Pair;
import pony.geom.Point;

using StringTools;

/**
 * TextWithSplitter
 * @author AxGord <axgord@gmail.com>
 */
@:nullSafety(Strict) class TextWithSplitter extends Text {

	public var glyphsPos(get, never): Array<Point<Float>>;

	private var glyphsPoints: Array<Pair<Point<Float>, Tile>> = [];

	@SuppressWarnings('checkstyle:MagicNumber')
	#if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function get_glyphsPos(): Array<Point<Float>> return glyphsPoints.map(gp -> gp.a);

	public inline function getFirstGlyphPos(?pos: Point<Float>): Point<Float> return @:nullSafety(Off) glyphsPoints[0].a;

	public inline function getGlyphsPos(?pos: Point<Float>): Array<Point<Float>>
		return pos == null ? glyphsPos : [ for (gp in glyphsPoints) gp.a + pos ];

	/**
	 * Split text to bitmaps
	 */
	public function split(?parent: Object, ?pos: Point<Float>): Array<Bitmap> {
		return [ for (gp in glyphsPoints) {
			final b: Bitmap = new Bitmap(gp.b, parent);
			b.color = color;
			if (sdfShader != null) b.addShader(sdfShader);
			(pos == null ? gp.a : gp.a + pos).setPosition(b);
			b;
		} ];
	}

	/**
	 * Lets heaps lay the glyphs out, then records the position of every glyph the same way heaps places it
	 */
	override private function initGlyphs(text: String, rebuild: Bool = true): Void {
		super.initGlyphs(text, rebuild);
		if (!rebuild) return;
		glyphsPoints = [];
		final lines: Array<String> = splitText(text).split('\n');
		final widths: Array<Float> = lines.map(lineWidth);
		final max: Float = switch textAlign {
			case MultilineCenter, MultilineRight: Math.ceil(calcWidth);
			case _: realMaxWidth < 0 ? 0 : Math.ceil(realMaxWidth);
		}
		final k: Float = switch textAlign {
			case Center, MultilineCenter: 0.5;
			case _: 1;
		}
		final dl: Float = font.lineHeight + lineSpacing;
		for (i in 0...lines.length) {
			var x: Float = switch textAlign {
				case Left: 0;
				case _: Math.ffloor((max - widths[i]) * k);
			}
			var prevChar: Int = -1;
			final line: String = lines[i];
			for (j in 0...line.length) {
				final cc: Int = line.fastCodeAt(j);
				final e: FontChar = font.getChar(cc);
				final offs: Float = e.getKerningOffset(prevChar);
				glyphsPoints.push(new Pair(new Point(x + offs, i * dl), e.t));
				x += e.width + offs + letterSpacing;
				prevChar = cc;
			}
		}
	}

	private function lineWidth(line: String): Float {
		var w: Float = 0;
		var prevChar: Int = -1;
		for (j in 0...line.length) {
			final cc: Int = line.fastCodeAt(j);
			final e: FontChar = font.getChar(cc);
			final offs: Float = e.getKerningOffset(prevChar);
			w += e.width + offs + letterSpacing;
			prevChar = cc;
		}
		return w;
	}

}
