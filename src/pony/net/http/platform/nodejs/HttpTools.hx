package pony.net.http.platform.nodejs;

import haxe.Json;
import js.node.Http;
import js.node.http.IncomingMessage;

/**
 * HttpTools
 * @author AxGord
 */
class HttpTools {

	public static function get(url: String, cb: String -> Void): Void {
		Http.get(url, (res: IncomingMessage) -> {
			if (res.statusCode == 200) {
				var r: String = '';
				res.on('data', function(chunk: String): Void r += chunk);
				res.on('end', function(): Void cb(r));
			} else {
				cb(null);
			}
		}).on('error', function(e: Dynamic): Void cb(null));
	}

	public static function getJson(url: String, cb: Dynamic -> Void): Void {
		get(url, (s: String) -> cb(Json.parse(s)));
	}

}
