package pony.text.tpl;

import pony.magic.SuperPuper;
import pony.text.tpl.TplData.TplShortTag;
import pony.text.tpl.TplData.TplTag;

/**
 * TplPut
 * @author AxGord
 */
@:build(com.dongxiguo.continuation.Continuation.cpsByMeta(':async'))
class TplPut<T1, T2> implements ITplPut implements SuperPuper {

	public var parent: ITplPut = null;
	public var a: T1;
	public var b: T2;

	public function new(a: T1, b: T2, parent: ITplPut) {
		this.a = a;
		this.b = b;
		this.parent = parent;
	}

	@:async public function tplData(d: TplData): String {
		if (d == null) return null;
		var r: String = '';
		var nt: String = null;
		if (d.length > 0) for (e in d) switch e {
			case Text(t1):
				if (nt != null) {
					final tt = killSpaceLeft(t1);
					r = tt != t1 ? killSpaceRight(r) + nt + tt : r + nt + t1;
					nt = null;
				} else {
					r += t1;
				}
			case Tag(t2):
				final s: String = @await tplTag(t2);

				if (nt != null) {
					final tt = killSpaceLeft(s);
					if (tt != s)
						r = killSpaceRight(r) + nt;
					else
						r += nt;
					nt = null;
				}

				final o = tagTrim(r, s, nt);
				nt = o.f;
				r = o.r;
			case ShortTag(t3):
				final s: String = @await tplShortTag(t3);

				if (nt != null) {
					final tt = killSpaceLeft(s);
					if (tt != s)
						r = killSpaceRight(r) + nt;
					else
						r += nt;
					nt = null;
				}

				final o = tagTrim(r, s, nt);
				nt = o.f;
				r = o.r;
		}
		return r;
	}

	@:async public function tplTag(d: TplTag): String {
		final na: Map<String, String> = [];
		if (d.args.iterator().hasNext()) for (k in d.args.keys()) na[k] = @await tplData(d.args[k]);

		final arg: String = @await tplData(d.arg);
		var content: TplData = d.content;
		final n: Array<String> = d.name.name.copy();
		var name: String = null;
		if (n.length > 1) {
			name = n.shift();
			content = [Tag({ name: { name: n, up: 0 }, args: d.args, arg: d.arg, content: content })];
		} else {
			name = n[0];
		}

		var o: ITplPut = this;
		for (_ in 0...d.name.up) {
			if (o.parent == null) throw 'This is root lvl, cant get up';
			o = o.parent;
		}
		return @await o.tag(name, content, arg, na, null);
	}

	@:async @:puper public function tag(name: String, content: TplData, arg: String, args: Map<String, String>, ?kid: ITplPut): String {
		return if (parent == null) {
			@await shortTag(name, arg);
		} else {
			final r: String = @await parentTag(name, content, arg, args, kid);
			if (r == '%$name%')
				@await shortTag(name, arg);
			else
				r;
		}
	}

	@:async public function tplShortTag(d: TplShortTag): String {
		final arg: String = @await tplData(d.arg);
		var content: TplData = null;
		final n: Array<String> = d.name.name.copy();
		var name: String = null;
		if (n.length > 1) {
			name = n.shift();
			content = [ShortTag({ name: { name: n, up: 0 }, arg: d.arg })];
		} else {
			name = n[0];
		}

		var o: ITplPut = this;
		for (_ in 0...d.name.up) {
			if (o.parent == null) throw 'This is root lvl, cant get up';
			o = o.parent;
		}
		return content == null ? @await o.shortTag(name, arg, null) : @await tag(name, content, arg, new Map<String, String>());
	}

	@:async @:puper public function shortTag(name: String, arg: String, ?kid: ITplPut): String {
		return parent == null ? '%$name%' : @await parentShortTag(name, arg, kid);
	}

	@:async public function sub(o: Dynamic, d: Dynamic, ?cl: Class<ITplPut>, ?content: TplData): String {
		return @await Tpl.go(o, d, this, cl, content);
	}

	@:async public function many(?d: Iterable<Dynamic>, ?i: Iterator<Dynamic>, cl: Dynamic, content: TplData, ?delemiter: String): String {
		return @await manyEasy(d, i, (e: Dynamic, cb: String -> Void) -> sub(this, e, cl, content, cb), delemiter);
	}

	/*
	@:async
	public function tagHelper(name:String, content:TplData, arg:String, args:Map<String, String>, ?kid:ITplPut):String {
		return @await tag(name, content, arg, args, kid);
	}
	 */
	@:async
	private inline function parentTag(name: String, content: TplData, arg: String, args: Map<String, String>, ?kid: ITplPut): String {
		return @await parent.tag(name, content, arg, args, kid != null ? kid : this);
	}

	@:async private function parentShortTag(name: String, arg: String, ?kid: ITplPut): String {
		return @await parent.shortTag(name, arg, kid != null ? kid : this);
	}

	@:async public static function manyEasy(
		?o: Iterable<Dynamic>, ?i: Iterator<Dynamic>, ?func: Dynamic -> (String -> Void) -> Void, ?delemiter: String
	): String {
		if (func == null) func = getString;
		if (o != null) i = o.iterator();
		if (delemiter == null) {
			var r: String = '';
			var f: Bool = true;

			for (e in i)
				if (f) {
					f = false;
					r += killSpaceRight(@await func(e));
				} else if (i.hasNext()) {
					r += killSpaceRight(killSpaceLeft(@await func(e)));
				} else {
					r += killSpaceLeft(@await func(e));
				}
			return r;
		}
		var r: String = '';
		var f: Bool = true;
		for (e in i)
			if (f) {
				f = false;
				r += @await func(e);
			} else {
				r += delemiter + (killSpaceLeft(@await func(e)));
			}
		return r;
	}

	private static function tagTrim(r: String, s: String, nt: String): { r: String, f: String } {
		if (s == '') {
			final nr: String = killSpaceRight(r);
			if (nr != r) nt = s;
		} else {
			{
				final ch: String = s.charAt(0);
				final ch2: String = s.charAt(1);

				if (ch == '\r') {
					if (ch2 == '\n') {
						r = killSpaceRight(r);
						s = s.substr(2);
					} else {
						final nr: String = killSpaceRight(r);
						if (nr != r) s = s.substr(1);
						r = nr;
					}
				} else if (ch == '\n') {
					r = killSpaceRight(r);
					s = s.substr(1);
				}
			}
			{
				final ch: String = s.charAt(s.length - 1);
				final ch2: String = s.charAt(s.length - 2);
				if (ch == '\r')
					s = ch2 == '\n' ? s.substr(0, s.length - 2) : killSpaceRight(s.substr(0, s.length - 1));
				else if (ch == '\n')
					s = s.substr(0, s.length - 1);
			}
		}
		return { r: r + s, f: nt };
	}

	private static function killSpaceRight(s: String): String {
		final n: Int = s.lastIndexOf('\n');
		final r: Int = s.lastIndexOf('\r');
		if (n != -1) return if (r == -1)
			killSpaceRightSub(s, n)
		else if (r + 1 == n)
			killSpaceRightSub(s, n)
		else
			s;
		return r == -1 ? s : killSpaceRightSub(s, r);
	}

	private static function killSpaceRightSub(s: String, r: Int): String {
		for (i in (r + 1) ... s.length) if (s.charAt(i) != ' ' && s.charAt(i) != '	') return s;
		return s.substr(0, r + 1);
	}

	private static function killSpaceLeft(s: String): String {
		final n: Int = s.indexOf('\n');
		final r: Int = s.indexOf('\r');
		return if (n == -1)
			r == -1 ? s : killSpaceLeftSub(s, r)
		else if (r == -1)
			killSpaceLeftSub(s, n)
		else if (r + 1 == n)
			r != 0 ? killSpaceLeftSub(s, r) : killSpaceLeftSub(s, r).substr(1)
		else
			s;
	}

	private static function killSpaceLeftSub(s: String, r: Int): String {
		for (i in 0...r) if (s.charAt(i) != ' ' && s.charAt(i) != '	') return s;
		return s.substr(r + 1);
	}

	private static function getString(v: Dynamic, cb: String -> Void): Void cb('$v');

}
