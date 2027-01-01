package pony.net.http.modules.mmodels;

import pony.db.mysql.MySQL;
import pony.fs.Dir;
import pony.net.http.WebServer;

using pony.Tools;
using Lambda;

/**
 * MModels
 * @author AxGord <axgord@gmail.com>
 */
@:build(com.dongxiguo.continuation.Continuation.cpsByMeta(':async'))
final class MModels implements IModule {

	public var lastActionId: Int;
	public var list: Map<String, Model>;
	public var db: MySQL;

	public function new(models: Array<Dynamic>, actions: Array<Dynamic>, db: MySQL) {
		this.db = db;

		lastActionId = 0;
		final actionsH = new Map<String, Dynamic>();
		for (cl in actions) {
			final n: String = Type.getClassName(cl);
			actionsH.set(n.substr(n.lastIndexOf('.') + 1), cl);
		}
		list = [];
		for (m in models) {
			var n: String = Type.getClassName(m);
			n = n.substr(n.lastIndexOf('.') + 1);
			if (!list.exists(n)) list[n] = Type.createInstance(m, [this, actionsH]);
		}

		db.connected.wait(dbReady);
	}

	public function init(dir: Dir, server: WebServer): Void {}

	public function connect(cpq: CPQ): EConnect {
		if (!cpq.connection.sessionStorage.exists('modelsActions'))
			cpq.connection.sessionStorage['modelsActions'] = new Map<Int, Dynamic>();

		final connectList: Map<String, ModelConnect> = [];

		for (k => model in list) switch model.connect(cpq) {
			case BREAK: return BREAK;
			case REG(obj): connectList[k] = cast obj;
			case NOTREG:
		}

		final post: Map<String, String> = cpq.connection.mix();
		final h: Map<String, Map<String, Map<String, String>>> = [];
		for (k in post.keys()) {
			final a: Array<String> = k.split('.');
			if (a.length != 3) continue;
			if (!h.exists(a[0])) h[a[0]] = new Map<String, Map<String, String>>();
			if (!h[a[0]].exists(a[1])) h[a[0]][a[1]] = new Map<String, String>();
			h[a[0]][a[1]][a[2]] = post[k];
		}
		for (k => value in h) if (list.exists(k) && connectList[k].action(value)) return BREAK;
		return REG(cast new MModelsConnect(this, cpq, connectList));
	}

	private function dbReady(): Void {
		trace('connected to db');
		prepare(function() trace('created'));
	}

	@:async private function prepare(): Void {
		for (m in list) @await m.prepare();
	}

}
