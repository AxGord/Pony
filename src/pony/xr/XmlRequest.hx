package pony.xr;

import haxe.xml.Access;
import haxe.xml.Fast;
import pony.ICanBeCopied;
import pony.Logable;
import pony.xr.modules.V;

using pony.Tools;
using pony.text.TextTools;

/**
 * XmlRequest
 * @author AxGord <axgord@gmail.com>
 */
class XmlRequest extends Logable implements ICanBeCopied<XmlRequest> {

	public var modules: Map<String, IXRModule>;

	public function new(modules: Array<IXRModule>) {
		this.modules = [ for (m in modules) Type.getClassName(Type.getClass(m)).split('.').last().toLowerCase() => m ];
		super();
	}

	public inline function run(
		x: Fast, initModules: Array<Class<Dynamic> -> IXRModule -> Void>, result: Dynamic -> Void, ?gxr: XmlRequest -> Void
	): Void {
		final xr: XmlRequest = copy();
		if (gxr != null) gxr(xr);
		for (m in xr.modules) if (Std.is(m, ICanBeCopied)) for (im in initModules) im(Type.getClass(m), m);
		final it: Iterator<Access> = x.elements;
		if (!it.hasNext()) {
			error('Empty');
			return;
		}
		function next(v: Dynamic): Void
			if (it.hasNext())
				xr._run(it.next(), next)
			else
				result(v);
		xr._run(it.next(), next);
	}

	public function copy(): XmlRequest {
		final o: XmlRequest = new XmlRequest([]);
		o.modules = [ for (name => m in modules) name => (Std.is(m, ICanBeCopied) ? untyped m.copy() : m) ];
		listenErrorAndLog(o);
		return o;
	}

	public function _run(x: Fast, result: Dynamic -> Void): Void {
		if (modules.exists(x.name))
			modules[x.name].run(this, x, result);
		else
			error('Unknown module: ${x.name}');
	}

	public function rf(x: Fast, result: Dynamic -> Void): Void {
		final it: Iterator<Access> = x.elements;
		if (it.hasNext()) {
			final e: Access = it.next();
			if (it.hasNext())
				error('Not single node');
			else
				_run(e, result);
		} else {
			final d: String = try {
				x.innerData;
			} catch (_: Dynamic) {
				null;
			};
			try {
				if (d == null) {
					result(null);
				} else if (d.charAt(0) == '%' && d.last() == '%') {
					final d: String = d.substr(1, d.length - 2);
					final m: V = cast modules['v'];
					result(m.values[d]);
				} else {
					result(d);
				}
			} catch (e: Dynamic) {
				error('$e');
			}
		}
	}

	public function ab(x: Fast, result: Dynamic -> Dynamic -> Void): Void {
		final it: Iterator<Access> = x.elements;
		if (it.hasNext()) {
			final e: Access = it.next();
			if (!it.hasNext()) {
				error('Not two node');
				return;
			}
			final e2: Access = it.next();
			if (it.hasNext()) {
				error('Not two node');
			} else {
				var ready: Bool = false;
				var r: Dynamic = null;
				_run(e, (d: Dynamic) -> {
					if (ready) {
						result(d, r);
					} else {
						r = d;
						ready = true;
					}
				});
				_run(e2, (d: Dynamic) -> {
					if (ready) {
						result(r, d);
					} else {
						r = d;
						ready = true;
					}
				});
			}
		} else {
			error('Not two node');
		}
	}

}
