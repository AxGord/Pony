package pony.ui.xml;

import pixi.core.display.DisplayObject;
import pixi.core.graphics.Graphics;
import pixi.core.math.shapes.Rectangle;
import pixi.core.renderers.webgl.filters.Filter;
import pixi.core.sprites.Sprite;
import pixi.extras.AnimatedSprite;
import pixi.extras.TilingSprite;
import pixi.filters.extras.GlowFilter;
import pony.color.UColor;
import pony.geom.Align;
import pony.geom.Border;
import pony.geom.IWH;
import pony.geom.Point;
import pony.magic.HasAbstract;
import pony.pixi.App;
import pony.pixi.ETextStyle;
import pony.pixi.FastMovieClip;
import pony.pixi.PixiAssets;
import pony.pixi.ui.AlignLayout;
import pony.pixi.ui.AutoButton;
import pony.pixi.ui.BGLayout;
import pony.pixi.ui.BText;
import pony.pixi.ui.Bar;
import pony.pixi.ui.Button;
import pony.pixi.ui.DrawShapeView;
import pony.pixi.ui.FSButton;
import pony.pixi.ui.IntervalLayout;
import pony.pixi.ui.LabelButton;
import pony.pixi.ui.Mask;
import pony.pixi.ui.RectButton;
import pony.pixi.ui.ScrollBox;
#if pixi_particles
import pony.pixi.ui.Particles;
#end
import pony.pixi.ui.Gradient;
import pony.pixi.ui.HtmlContainer;
import pony.pixi.ui.HtmlVideoUI;
import pony.pixi.ui.HtmlVideoUIFS;
import pony.pixi.ui.LogableSprite;
import pony.pixi.ui.ProgressBar;
import pony.pixi.ui.RenderBox;
import pony.pixi.ui.RubberLayout;
import pony.pixi.ui.SizedSprite;
import pony.pixi.ui.SpinLoader;
import pony.pixi.ui.StepSlider;
import pony.pixi.ui.SubApp;
import pony.pixi.ui.TextBox;
import pony.pixi.ui.TextButton;
import pony.pixi.ui.TimeBar;
import pony.pixi.ui.ZeroPlace;
import pony.pixi.ui.slices.SliceTools;
import pony.time.DeltaTime;
import pony.time.Time;

using pony.text.TextTools;
using pony.pixi.PixiExtends;

/**
 * PixiXmlUi
 * @author AxGord <axgord@gmail.com>
 */
#if !macro
@:autoBuild(pony.ui.xml.XmlUiBuilder.build(pony.ui.AssetManager, {
	free: pixi.core.sprites.Sprite,
	mask: pony.pixi.ui.Mask,
	vgrad: pony.pixi.ui.Gradient,
	hgrad: pony.pixi.ui.Gradient,
	spinloader: pony.pixi.ui.SpinLoader,
	layout: pony.pixi.ui.TLayout,
	zeroplace: pony.pixi.ui.ZeroPlace,
	image: pixi.core.sprites.Sprite,
	tile: pixi.extras.TilingSprite,
	text: pony.pixi.ui.BText,
	bar: pony.pixi.ui.Bar,
	vscroll: pony.pixi.ui.ScrollBox,
	progressbar: pony.pixi.ui.ProgressBar,
	timebar: pony.pixi.ui.TimeBar,
	button: pony.pixi.ui.Button,
	rectbutton: pony.pixi.ui.RectButton,
	autobutton: pony.pixi.ui.AutoButton,
	fsbutton: pony.pixi.ui.FSButton,
	lbutton: pony.pixi.ui.LabelButton,
	textbox: pony.pixi.ui.TextBox,
	rect: pixi.core.graphics.Graphics,
	line: pixi.core.graphics.Graphics,
	circle: pixi.core.graphics.Graphics,
	textbutton: pony.pixi.ui.TextButton,
	clip: pixi.extras.AnimatedSprite,
	fastclip: pixi.core.sprites.Sprite,
	slider: pony.pixi.ui.StepSlider,
	slice: pony.pixi.ui.slices.SliceSprite,
	video: pony.pixi.ui.HtmlVideoUI,
	fsvideo: pony.pixi.ui.HtmlVideoUIFS,
	html: pony.pixi.ui.HtmlContainer,
	subapp: pony.pixi.ui.SubApp,
	render: pony.pixi.ui.RenderBox,
	drawshape: pony.pixi.ui.DrawShapeView,
	#if pixi_particles
	particles: pony.pixi.ui.Particles
	#end
}))
#end
#if (haxe_ver >= 4.2) abstract #end
class PixiXmlUi extends LogableSprite implements HasAbstract {

	private static inline final PX: String = 'px ';
	private static inline final GLOW_FILTER_OFFSET: Int = 2;

	public var app(default, null): App;

	private final _filters: Map<String, Filter> = [];
	private final tweens: TweenMap<Dynamic> = [];

	private var _scale: Float = 1;

	@SuppressWarnings('checkstyle:MagicNumber')
	#if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function parseSizePointFloat(a: Dynamic<String>): Point<Float> {
		return new Point<Float>(parseAndScale(a.w), parseAndScale(a.h));
	}

	@SuppressWarnings('checkstyle:MagicNumber')
	#if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function parseFloat(s: String): Float {
		return s == null ? 0 : Std.parseFloat(s);
	}

	@SuppressWarnings('checkstyle:MagicNumber')
	#if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function parseAndScaleWithoutNull(s: String): Float {
		return Std.parseFloat(s) * _scale;
	}

	@SuppressWarnings('checkstyle:MagicNumber')
	#if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function parseAndScale(s: String): Float {
		return s == null ? 0 : parseAndScaleWithoutNull(s);
	}

	@SuppressWarnings('checkstyle:MagicNumber')
	#if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function parseAndScaleInt(s: String): Int {
		return s == null ? 0 : Std.int(Std.parseInt(s) * _scale);
	}

	@SuppressWarnings('checkstyle:MagicNumber')
	#if (haxe_ver >= 4.2) extern #else @:extern #end
	private inline function scaleBorderInt(s: String): Border<Int> return cast(Border.fromString(s) * _scale);

	private function createUIElement(name: String, attrs: Dynamic<String>, content: Array<Dynamic>, textContent: String): Dynamic {
		if (attrs.reverse.isTrue()) content.reverse();
		final obj: DisplayObject = switch name {
			case 'free':
				final s: SizedSprite = new SizedSprite(new Point(parseAndScale(attrs.w), parseAndScale(attrs.h)));
				for (e in content) s.addChild(e);
				s;
			case 'rect':
				final color: UColor = UColor.fromString(attrs.color);
				final g: Graphics = new Graphics();
				g.lineStyle();
				g.beginFill(color.rgb, color.invertAlpha.af);
				if (attrs.round == null)
					g.drawRect(0, 0, parseAndScale(attrs.w), parseAndScale(attrs.h));
				else
					g.drawRoundedRect(0, 0, parseAndScale(attrs.w), parseAndScale(attrs.h), parseAndScaleInt(attrs.round));
				g.endFill();
				g;
			case 'line':
				final color: UColor = UColor.fromString(attrs.color);
				final g: Graphics = new Graphics(true);
				g.lineStyle(parseAndScale(attrs.size), color.rgb, color.invertAlpha.af);
				g.moveTo(0, 0);
				g.lineTo(parseAndScale(attrs.w), parseAndScale(attrs.h));
				g;
			case 'circle':
				final g: Graphics = new Graphics();
				if (attrs.line != null) {
					final a: Array<String> = attrs.line.split(' ');
					if (a[0].charAt(0) == '#') a.unshift(a.pop());
					final lsize: Float = parseAndScale(a[0]);
					final lcolor: UColor = UColor.fromString(a[1]);
					g.lineStyle(lsize, lcolor.rgb, lcolor.invertAlpha.af);
				} else {
					g.lineStyle();
				}
				if (attrs.color != null) {
					final color: UColor = UColor.fromString(attrs.color);
					g.beginFill(color.rgb, color.invertAlpha.af);
				}
				g.drawCircle(0, 0, parseAndScale(attrs.r));
				g.endFill();
				g;
			case 'hgrad':
				new Gradient(parseSizePointFloat(attrs), attrs.colors, false, app);
			case 'vgrad':
				new Gradient(parseSizePointFloat(attrs), attrs.colors, true, app);
			case 'spinloader':
				new SpinLoader(
					parseAndScaleInt(attrs.trackRadius), parseAndScaleInt(attrs.circleRadius), attrs.color, parseFloat(attrs.spin), app
				);
			case 'layout':
				final align: Null<Align> = Align.fromString(attrs.align);
				if (attrs.src != null) {
					final l: BGLayout = new BGLayout(
						PixiAssets.image(attrs.src, attrs.name), attrs.vert.isTrue(), scaleBorderInt(attrs.border)
					);
					for (e in content) l.add(e);
					l;
				} else if (attrs.iv != null) {
					final l: IntervalLayout = new IntervalLayout(parseAndScaleInt(attrs.iv), true, scaleBorderInt(attrs.border), align);
					for (e in content) l.add(e);
					l;
				} else if (attrs.ih != null) {
					final l: IntervalLayout = new IntervalLayout(parseAndScaleInt(attrs.ih), false, scaleBorderInt(attrs.border), align);
					for (e in content) l.add(e);
					l;
				} else if (attrs.w != null || attrs.h != null) {
					final r: RubberLayout = new RubberLayout(
						parseAndScale(attrs.w), parseAndScale(attrs.h), attrs.vert.isTrue(), scaleBorderInt(attrs.border),
						attrs.padding == null ? true : attrs.padding.isTrue(), align
					);
					for (e in content) r.add(e);
					r;
				} else {
					final s: AlignLayout = new AlignLayout(align, scaleBorderInt(attrs.border));
					for (e in content) s.add(e);
					s;
				}
			case 'zeroplace':
				final s: ZeroPlace = new ZeroPlace();
				for (e in content) s.add(e);
				s;
			case 'image':
				PixiAssets.image(attrs.src, attrs.name);
			case 'tile':
				new TilingSprite(PixiAssets.texture(attrs.src, attrs.name), parseAndScale(attrs.w), parseAndScale(attrs.h));
			case 'mask':
				final o: Mask = new Mask(
					parseAndScaleWithoutNull(attrs.w), parseAndScaleWithoutNull(attrs.h), parseAndScaleInt(attrs.radius), content.shift()
				);
				for (e in content) o.addChild(e);
				o;
			case 'slice':
				final s: pony.pixi.ui.slices.SliceSprite = SliceTools.getSliceSprite(attrs.name, attrs.src, parseAndScale(attrs.creep));
				if (attrs.w != null) s.sliceWidth = parseAndScale(attrs.w);
				if (attrs.h != null) s.sliceHeight = parseAndScale(attrs.h);
				s;
			case 'clip':
				final data: Array<String> = if (attrs.name != null) {
					final a: Array<String> = attrs.name.split('|');
					final p: Array<String> = a[1].split('...');
					[ for (n in new IntIterator(Std.parseInt(p[0]), Std.parseInt(p[1])))
						a[0] + Tools.FloatTools._toFixed(n, 0, p[0].length) + a[2]
					];
				} else {
					attrs.frames.split(',').map(StringTools.trim);
				}
				final m: AnimatedSprite = AnimatedSprite.fromFrames(data);
				if (attrs.speed != null) m.animationSpeed = Std.parseFloat(attrs.speed);
				m.loop = !attrs.loop.isFalse();
				if (attrs.play.isTrue()) m.play();
				m;
			case 'fastclip':
				final data: Array<String> = if (attrs.name != null) {
					final a: Array<String> = attrs.name.split('|');
					final p: Array<String> = a[1].split('...');
					[ for (n in new IntIterator(Std.parseInt(p[0]), Std.parseInt(p[1])))
						a[0] + Tools.FloatTools._toFixed(n, 0, p[0].length) + a[2]
					];
				} else {
					attrs.frames.split(',').map(StringTools.trim);
				}

				final clip: FastMovieClip = FastMovieClip.fromStorage(
					data, Std.parseFloat(attrs.frameTime), attrs.fixedTime.isTrue(), attrs.smoothAnim, attrs.src.charCount(',')
				);
				clip.loop = !attrs.loop.isFalse();
				if (attrs.play.isTrue()) clip.play();

				clip.get();
			case 'textbox':
				final font: { name: String, size: Int } = { name: attrs.font, size: parseAndScaleInt(attrs.size) };
				final text: String = textTransform(putData(textContent), attrs.transform);
				final style: ETextStyle = ETextStyle.BITMAP_TEXT_STYLE({ font: font, tint: UColor.fromString(attrs.color).rgb });
				final s: Sprite = PixiAssets.image(attrs.src, attrs.name);
				s.visible = !attrs.hidebg.isTrue();
				new TextBox(s, text, style, scaleBorderInt(attrs.border), attrs.nocache.isTrue(), attrs.shadow.isTrue());
			case 'text':
				// var font = parseAndScaleInt(attrs.size) + 'px ' + attrs.font;
				final font: { name: String, size: Int } = { name: attrs.font, size: parseAndScaleInt(attrs.size) };
				final text: String = textTransform(putData(textContent), attrs.transform);
				final style = { font: font, tint: UColor.fromString(attrs.color).rgb, align: cast attrs.align };
				new BText(text, style, attrs.ansi, attrs.shadow.isTrue(), app);
			case 'lbutton':
				final b: LabelButton = new LabelButton(
					splitAttr(attrs.skin), attrs.vert.isTrue(), scaleBorderInt(attrs.border), !attrs.padding.isFalse(), attrs.src,
					attrs.dac == null ? null : Std.parseFloat(attrs.dac)
				);
				for (c in content) b.add(c);
				if (attrs.w != null) b.button.setWidth(parseAndScaleInt(attrs.w));
				if (attrs.h != null) b.button.setHeight(parseAndScaleInt(attrs.h));
				b;
			case 'button':
				final b: Button = new Button(splitAttr(attrs.skin), attrs.src);
				if (attrs.w != null) b.setWidth(parseAndScaleInt(attrs.w));
				if (attrs.h != null) b.setHeight(parseAndScaleInt(attrs.h));
				b;
			case 'rectbutton':
				final b: RectButton = new RectButton(
					new Point(parseAndScaleInt(attrs.w), parseAndScaleInt(attrs.h)), attrs.color.split(' ').map(UColor.fromString),
					attrs.vert.isTrue(), scaleBorderInt(attrs.border)
				);
				for (c in content) b.add(c);
				b;
			case 'autobutton':
				new AutoButton(PixiAssets.image(attrs.src, attrs.name));
			case 'fsbutton':
				new FSButton(splitAttr(attrs.skin), attrs.src);
			case 'slider':
				final b: StepSlider = new StepSlider(
					new LabelButton(splitAttr(attrs.skin), attrs.vert.isTrue(), scaleBorderInt(attrs.border), attrs.src),
					parseAndScale(attrs.w), parseAndScale(attrs.h), attrs.invert.isTrue(), !attrs.draggable.isFalse()
				);
				if (attrs.step != null) b.sliderCore.percentStep = Std.parseFloat(attrs.step);
				for (c in content) b.add(c);
				b;
			case 'textbutton':
				final font: String = parseAndScaleInt(attrs.size) + PX + attrs.font;
				final text: String = textTransform(putData(textContent), attrs.transform);
				new TextButton(
					attrs.color.split(' ').map(UColor.fromString), text, font, attrs.ansi, parseAndScale(attrs.line),
					parseAndScale(attrs.linepos)
				);
			case 'bar':
				final b: Border<Int> = scaleBorderInt(attrs.border);
				new Bar(
					new Point(parseAndScaleInt(attrs.w), parseAndScaleInt(attrs.h)), attrs.begin, attrs.fill, new Point(b.left, b.top),
					attrs.invert.isTrue(), attrs.src != null, parseAndScaleInt(attrs.creep), attrs.smooth.isTrue()
				);
			case 'vscroll':
				final b: ScrollBox = new ScrollBox(
					parseAndScale(attrs.w), parseAndScale(attrs.h), true, false, attrs.color != null ? UColor.fromString(attrs.color) : 0,
					attrs.bar != null ? parseAndScale(attrs.bar) : 8, attrs.wheel != null ? parseAndScale(attrs.wheel) : 1
				);
				for (c in content) b.add(c);
				b;
			case 'progressbar':
				final font: Null<String> = attrs.font == null ? null : parseAndScaleInt(attrs.size) + PX + attrs.font;
				new ProgressBar(
					attrs.bg, attrs.begin, attrs.fill, attrs.anim, attrs.animspeed == null ? null : (attrs.animspeed: Time),
					scaleBorderInt(attrs.border),
					font == null ? null : ETextStyle.BITMAP_TEXT_STYLE({ font: font, tint: UColor.fromString(attrs.color).rgb }),
					attrs.shadow.isTrue(), attrs.invert.isTrue(), font == null || attrs.src.indexOf(',') != -1,
					parseAndScaleInt(attrs.creep), attrs.smooth.isTrue()
				);
			case 'timebar':
				final font: String = parseAndScaleInt(attrs.size) + PX + attrs.font;
				new TimeBar(
					attrs.bg, attrs.begin, attrs.fill, attrs.anim, attrs.animspeed == null ? null : (attrs.animspeed: Time),
					scaleBorderInt(attrs.border), ETextStyle.BITMAP_TEXT_STYLE({ font: font, tint: UColor.fromString(attrs.color).rgb }),
					attrs.shadow.isTrue(), attrs.invert.isTrue(), attrs.src.indexOf(',') != -1, parseAndScaleInt(attrs.creep)
				);
			case 'video':
				final video: HtmlVideoUI = new HtmlVideoUI(
					{ x: parseAndScale(attrs.x), y: parseAndScale(attrs.y), width: parseAndScale(attrs.w), height: parseAndScale(attrs.h) },
					attrs.css, app, attrs.ceil.isTrue(), attrs.fixed.isTrue()
				);
				final src: String = attrs.src;
				if (src != null) video.video.loadVideo(src);
				video;

			case 'fsvideo':
				var fspos: Point<Float> = null;
				if (attrs.fspos != null) {
					final a: Array<Float> = attrs.fspos.split(' ').map(Std.parseFloat);
					fspos = a.length == 1 ? new Point<Float>(a[0], a[0]) : new Point<Float>(a[0], a[1]);
				}
				final video: HtmlVideoUIFS = new HtmlVideoUIFS(
					{ x: parseAndScale(attrs.x), y: parseAndScale(attrs.y), width: parseAndScale(attrs.w), height: parseAndScale(attrs.h) },
					attrs.fsborder != null ? (attrs.fsborder: Border<Float>) : null, fspos, attrs.css, attrs.fscss, attrs.transition, app,
					attrs.clicktimeout, attrs.ceil.isTrue(), attrs.fixed.isTrue()
				);
				final src: String = attrs.src;
				if (src != null) video.video.loadVideo(src);
				video;

			case 'html':
				final c: HtmlContainer = new HtmlContainer(
					{ x: parseAndScale(attrs.x), y: parseAndScale(attrs.y), width: parseAndScale(attrs.w), height: parseAndScale(attrs.h) },
					app, attrs.ceil.isTrue(), attrs.fixed.isTrue()
				);
				if (attrs.div.isTrue()) {
					final div = js.Browser.document.createDivElement();
					if (attrs.src != null) div.innerHTML = PixiAssets.text(attrs.src);
					if (attrs.color != null) div.style.backgroundColor = attrs.color;
					app.element.appendChild(div);
					c.targetStyle = div.style;
					c.element = div;
				}
				c;

			case 'subapp':
				final c: SubApp = new SubApp({
					x: parseAndScaleInt(attrs.x),
					y: parseAndScaleInt(attrs.y),
					width: parseAndScaleInt(attrs.w),
					height: parseAndScaleInt(attrs.h)
				}, app, !attrs.ceil.isFalse(), attrs.fixed.isTrue());
				if (!attrs.div.isFalse()) {
					final div = js.Browser.document.createDivElement();
					if (attrs.color != null) div.style.backgroundColor = attrs.color;
					app.element.appendChild(div);
					c.targetStyle = div.style;
					c.element = div;
				}
				c.init();
				c;

			case 'render':
				final r: RenderBox = new RenderBox(parseAndScale(attrs.w), parseAndScale(attrs.h), attrs.canvas.isTrue());
				for (c in content) r.addElement(c);
				r.update();
				r;

			case 'drawshape':
				final ds: DrawShapeView = new DrawShapeView(new Point<Int>(parseAndScaleInt(attrs.w), parseAndScaleInt(attrs.h)));
				if (attrs.enabled.isTrue()) ds.enable();
				ds.onLog << log;
				ds.onError << error;
				ds;
			#if pixi_particles
			case 'particles':
				final src: Array<String> = attrs.src.split(',').map(StringTools.trim);
				if (attrs.img != null) {
					new Particles(src[0], attrs.img.split(',').map(StringTools.trim), src[1]);
				} else {
					final cfg: Null<String> = src.shift();
					new Particles(cfg, src);
				}
			#end

			case _:
				customUIElement(name, attrs, content);
		}

		if (attrs.pivot != null) {
			final a: Array<String> = attrs.pivot.split(' ');
			final sprite: Sprite = cast obj;
			final w: Float = sprite.width;
			final h: Float = sprite.height;
			obj.pivot.set(Std.parseFloat(a[0]) * w, a.length == 1 ? Std.parseFloat(a[0]) * h : Std.parseFloat(a[1]) * h);
		}

		if (attrs.notouch.isTrue()) {
			obj.interactive = false;
			obj.interactiveChildren = false;
			obj.hitArea = new Rectangle(0, 0, 0, 0);
		}
		if (attrs.r != null) obj.rotation = Std.parseFloat(attrs.r) * Math.PI / 180;
		if (attrs.alpha != null) obj.alpha = Std.parseFloat(attrs.alpha);
		if (attrs.scale != null) {
			final a: Array<String> = attrs.scale.split(' ');
			if (a.length == 1)
				obj.scale.set(Std.parseFloat(a[0]));
			else
				obj.scale.set(Std.parseFloat(a[0]), Std.parseFloat(a[1]));
		}

		if (attrs.filters != null) {
			final a: Array<Null<Filter>> = [];
			for (f in splitAttr(attrs.filters)) if (_filters.exists(f)) {
				a.push(_filters[f]);
				if (Std.is(_filters[f], GlowFilter)) {
					final obj: Sprite = cast obj;
					final g: GlowFilter = cast _filters[f];
					final s: Float = g.outerStrength + GLOW_FILTER_OFFSET;
					var f: Void -> Void = null;
					f = Std.is(obj, IWH)
						? function() {
							if (obj.parent == null) {
								DeltaTime.fixedUpdate >> f;
								app.onResize >> f;
							} else {
								obj.setFilterArea(s);
								final size: Point<Float> = cast(obj, IWH).size;
								obj.filterArea.width = size.x + s * 2;
								obj.filterArea.height = size.y + s * 2;
							}
						}
						: function() {
							if (obj.parent == null) {
								DeltaTime.fixedUpdate >> f;
								app.onResize >> f;
							} else {
								obj.setFilterArea(s);
							}
						};

					if (attrs.dyn.isTrue()) {
						DeltaTime.fixedUpdate << f;
					} else {
						DeltaTime.skipUpdate(f);
						app.onResize << f;
					}
				}
			}
			if (a.length > 0) obj.filters = a;
		}

		if (attrs.x != null) obj.x = parseAndScale(attrs.x);
		if (attrs.y != null) obj.y = parseAndScale(attrs.y);

		if (attrs.flipx.isTrue()) {
			PixiExtends.flipX(cast obj);
			PixiExtends.flipXpos(cast obj);
		}

		if (attrs.flipy.isTrue()) {
			PixiExtends.flipY(cast obj);
			PixiExtends.flipYpos(cast obj);
		}

		if (attrs.visible.isFalse()) obj.visible = false;

		return obj;
	}

	private function putData(c: String): String return c; // noqa: prefer-inline

	private function customUIElement(name: String, attrs: Dynamic<String>, content: Array<Dynamic>): Dynamic
		throw 'Unknown component $name';

	@:abstract private function _createUI(): DisplayObject;

	private function createUI(?app: App, scale: Float = 1): Void {
		if (this.app == null) this.app = app == null ? App.main : app;
		_scale = scale;
		addChild(_createUI());
	}

	private function createFilters(data: Dynamic<Dynamic<String>>): Void {
		for (name in Reflect.fields(data)) {
			final d: Dynamic<String> = Reflect.field(data, name);
			if (d.nomobile.isTrue() && JsTools.isMobile) continue;

			final f: Filter = switch Reflect.field(d, 'extends') {
				// case 'shadow':
				// new DropShadowFilter();
				case 'glow':
					new GlowFilter(
						Std.parseInt(d.distance), Std.parseFloat(d.outerStrength), Std.parseFloat(d.innerStrength), (d.color: UColor),
						Std.parseFloat(d.quality)
					);
				case _:
					throw 'Unknown filter';
			}

			// for (n in Reflect.fields(d)) if (n != 'extends')
			//	Reflect.setProperty(f, n, Std.parseFloat(Reflect.field(d, n)));
			_filters[name] = f;
		}
	}

	private static function textTransform(text: String, transform: String): String {
		return switch transform {
			case 'uppercase': text.toUpperCase();
			case 'lowercase': text.toLowerCase();
			case _: text;
		}
	}

	private static function splitAttr(s: String): Array<String> {
		return s.split(',').map(StringTools.trim).map(function(v): String return v == '' ? null : v);
	}

}
