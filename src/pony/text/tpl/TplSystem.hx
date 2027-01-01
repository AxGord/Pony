package pony.text.tpl;

import pony.Fast;
import pony.fs.Dir;
import pony.fs.File;
import pony.fs.Unit;
import pony.text.tpl.TplData.TplStyle;

using StringTools;
using Lambda;
using pony.Tools;

typedef Manifest = {
	title: String,
	author: String,
	email: String,
	www: String,
	_extends: Array<String>,
	version: { major: Int, minor: Int },
	license: String,
	language: String
}

@:build(com.dongxiguo.continuation.Continuation.cpsByMeta(':async'))
class PagesPut extends TplPut<TplSystem, {}> {

	private final included: List<String> = new List<String>();

	@:async override public function tag(name: String, content: TplData, arg: String, args: Map<String, String>, ?kid: ITplPut): String {
		switch name {
			case 'htmlEscape':
				return StringTools.htmlEscape(@await kid.tplData(content));
			case 'include':
				arg = arg.replace('-', '/');
				if (args.exists('once')) {
					if (included.indexOf(arg) == -1)
						included.push(arg);
					else
						return '';
				}
				final d: TplDir = a.includes;
				if (d.exists(arg)) {
					var c: String = null;
					c = kid != null ? @await kid.tplData(content) : @await tplData(content);
					return @await d.gen(arg, null, new IncludePut({ content: c, args: args }, null, kid));
				} else {
					return '! Not found include $arg !';
				}
			case _:
				return @await super.tag(name, content, arg, args, kid);
		}
	}

	@:async override public function shortTag(name: String, arg: String, ?kid: ITplPut): String {
		return name == 'include' ? @await tag(name, null, arg, new Map<String, String>(), kid) : @await super.shortTag(name, arg, kid);
	}

}

@:build(com.dongxiguo.continuation.Continuation.cpsByMeta(':async'))
class IncludePut extends TplPut<{ content: String, args: Map<String, String> }, {}> {

	@:async override public function shortTag(name: String, arg: String, ?kid: ITplPut): String {
		return if (name == 'content')
			a.content
		else if (a.args.exists(name))
			a.args.get(name)
		else
			@await super.shortTag(name, arg, kid);
	}

}

/**
 * TplSystem
 * @author AxGord
 */
@:build(com.dongxiguo.continuation.Continuation.cpsByMeta(':async'))
class TplSystem {

	public var manifest: Manifest = null;
	public var includes: TplDir;
	public var name: String;
	public var _static: Map<String, File>;

	private final pages: TplDir;

	public function new(dir: Dir, ?c: Class<ITplPut>, o: Dynamic, ?s: TplStyle) {
		name = (dir: Unit).name;
		pages = new TplDir(dir + 'pages', c, o, s);
		includes = new TplDir(dir + 'includes', TplPut, null, s);
		_static = [ for (e in ((dir + 'static'): Dir).contentRecursiveFiles()) e.name => e ];
	}

	public inline function exists(n: String): Bool return pages.exists(n);

	@:async public function gen(n: String, ?d: Dynamic): String {
		return @await pages.gen(n, d, new PagesPut(this, null, null));
	}

	public static function parseManifest(f: File): Manifest {
		final x: Fast = XmlTools.fast(f.content).node.manifest;
		function g(n: String): Null<Null<String>> return x.hasNode.resolve(n) ? x.node.resolve(n).innerData.trim() : null;
		return {
			title: g('title'),
			author: g('author'),
			email: g('email'),
			www: g('www'),
			version: {
				if (x.hasNode.resolve('version')) {
					final v: Array<Int> = x.node.resolve('version').innerData.split('.').map(StringTools.trim).map(Std.parseInt);
					{ major: v[0], minor: v[1] };
				} else {
					null;
				}
			},
			_extends: x.hasNode.resolve('extends') ? x.node.resolve('extends').innerData.split(',').map(StringTools.trim) : [],
			license: g('license'),
			language: g('language')
		};
	}

}
