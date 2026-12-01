package pony.text;

import pony.math.MathTools;
import pony.SPair;

using StringTools;
using Lambda;

#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.Serializer;
#end

#if (haxe_ver >= 4.2) enum #else @:enum #end
abstract AnsiForeground(UInt) to UInt {

	final Default = 39;
	final Black = 30;
	final Red = 31;
	final Green = 32;
	final Yellow = 33;
	final Blue = 34;
	final Magenta = 35;
	final Cyan = 36;
	final LightGray = 37;
	final DarkGray = 90;
	final LightRed = 91;
	final LightGreen = 92;
	final LightYellow = 93;
	final LightBlue = 94;
	final LightMagenta = 95;
	final LightCyan = 96;
	final White = 97;

}

/**
 * TextTools
 * @author AxGord <axgord@gmail.com>
 */
@SuppressWarnings('checkstyle:MagicNumber')
@:nullSafety(Strict) class TextTools {

	public static inline final MODULE: String = 'pony.text.TextTools';
	public static var letters: Map<String, String> = [
		'en' => 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
		'ru' => 'АБВГДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ',
		'num' => '0123456789'
	];
	private static inline final FIRST_ANSI_ID: Int = 192;

	/**
	 * Using delimiter for get splited string pair. Search from left to right.
	 * @param str - string
	 * @param delimiter - symbol for split string
	 * @param startIndex - start search delimiter from this value
	 * @return splited string pair
	 */
	public static inline function firstSplit(str: String, delimiter: String, ?startIndex: Int): SPair<String> {
		final index: Int = startIndex != null ? str.indexOf(delimiter, startIndex) : str.indexOf(delimiter);
		return index == -1 ? new SPair<String>(str, '') : new SPair<String>(str.substr(0, index), str.substr(index + delimiter.length));
	}

	/**
	 * Using delimiter for get splited string pair. Search from right to left.
	 * @param str - string
	 * @param delimiter - symbol for split string
	 * @param startIndex - start search delimiter from this value
	 * @return splited string pair
	 */
	public static inline function lastSplit(str: String, delimiter: String, ?startIndex: Int): SPair<String> {
		final index: Int = startIndex != null ? str.lastIndexOf(delimiter, startIndex) : str.lastIndexOf(delimiter);
		return index == -1 ? new SPair<String>(str, '') : new SPair<String>(str.substr(0, index), str.substr(index + delimiter.length));
	}

	public static inline function allAfterWithNull(str: String, delimiter: String, ?startIndex: Int): Null<String> {
		final index: Int = str.indexOf(delimiter, startIndex);
		return index == -1 ? null : str.substr(index + delimiter.length);
	}

	public static function allAfter(str: String, delimiter: String, ?startIndex: Int): String {
		final r: Null<String> = allAfterWithNull(str, delimiter, startIndex);
		return r != null ? r : str;
	}

	public static inline function allAfterLastWithNull(str: String, delimiter: String, ?startIndex: Int): Null<String> {
		final index: Int = startIndex == null ? str.lastIndexOf(delimiter) : str.lastIndexOf(delimiter, startIndex);
		return index == -1 ? null : str.substr(index + delimiter.length);
	}

	public static function allAfterLast(str: String, delimiter: String, ?startIndex: Int): String {
		final r: Null<String> = allAfterLastWithNull(str, delimiter, startIndex);
		return r != null ? r : str;
	}

	public static inline function allBeforeWithNull(str: String, delimiter: String, ?startIndex: Int): Null<String> {
		final index: Int = str.indexOf(delimiter, startIndex);
		return index == -1 ? null : str.substr(0, index);
	}

	public static function allBefore(str: String, delimiter: String, ?startIndex: Int): String {
		final r: Null<String> = allBeforeWithNull(str, delimiter, startIndex);
		return r != null ? r : str;
	}

	public static inline function allBeforeLastWithNull(str: String, delimiter: String, ?startIndex: Int): Null<String> {
		final index: Int = startIndex == null ? str.lastIndexOf(delimiter) : str.lastIndexOf(delimiter, startIndex);
		return index == -1 ? null : str.substr(0, index);
	}

	public static function allBeforeLast(str: String, delimiter: String, ?startIndex: Int): String {
		final r: Null<String> = allBeforeLastWithNull(str, delimiter, startIndex);
		return r != null ? r : str;
	}

	public static inline function extract(str: String, begin: String, end: String): Null<String> {
		final after: Null<String> = allAfterWithNull(str, begin);
		return after != null ? allBeforeWithNull(after, end) : null;
	}

	public static function onlyLetters(str: String, lang: String = 'en'): String {
		final ls: Null<String> = letters[lang];
		if (ls == null) throw 'Not supported lang';
		var result: String = '';
		for (i in 0...str.length) {
			final char: String = str.charAt(i);
			if (ls.indexOf(char) != -1) result += char;
		}
		return result;
	}

	public static function onlyLettersWithLower(str: String, lang: String = 'en'): String {
		final ls: Null<String> = letters[lang];
		if (ls == null) throw 'Not supported lang';
		var result: String = '';
		for (i in 0...str.length) {
			final char: String = str.charAt(i);
			if (ls.indexOf(char.toUpperCase()) != -1) result += char;
		}
		return result;
	}

	public static function haveAnySymbolFromList(str: String, list: String): Bool {
		for (i in 0...list.length) if (str.indexOf(list.charAt(i)) != -1) return true;
		return false;
	}

	public static function haveAllSymbolsFromList(str: String, list: String): Bool {
		for (i in 0...list.length) if (str.indexOf(list.charAt(i)) == -1) return false;
		return true;
	}

	public static inline function haveNumbers(str: String): Bool return @:nullSafety(Off) haveAnySymbolFromList(str, letters['num']);

	public static function convertToANSI(s: String, lang: String): String {
		lang = lang.split('_')[0];
		if (!letters.exists(lang)) return s;
		var r: String = '';
		for (i in 0...s.length) r += getANSILetter(s.charAt(i), lang);
		return r;
	}

	private static function getANSILetter(s: String, lang: String): String {
		var l: Null<String> = letters[lang];
		if (l == null) throw 'Not supported lang';
		for (i in 0...l.length) if (l.charAt(i) == s) return String.fromCharCode(i + FIRST_ANSI_ID);
		l = l.toLowerCase();
		for (i in 0...l.length) if (l.charAt(i) == s) return String.fromCharCode(l.length + i + FIRST_ANSI_ID);
		return s;
	}

	public static function checkLang(s: String, lang: String): Bool {
		final l: Null<String> = letters[lang];
		if (l == null) throw 'Not supported lang';
		for (i in 0...s.length) if (l.indexOf(s.charAt(i).toUpperCase()) != -1) return true;
		return false;
	}

	public static inline function exists(s: String, ch: String): Bool return s.indexOf(ch) != -1;

	public static function repeat(s: String, count: Int): String {
		var r: String = '';
		while (count-- > 0) r += s;
		return r;
	}

	public static inline function isTrue(s: String): Bool return return s != null && s.toLowerCase().trim() == 'true';

	public static inline function isFalse(s: String): Bool return return s != null && s.toLowerCase().trim() == 'false';

	public static function explode(s: String, delimiters: Array<String>): Array<String> {
		var r: Array<String> = [s];
		for (d in delimiters) {
			final sr: Array<String> = [ for (e in r) for (se in e.split(d)) if (se != '') se ];
			r = sr;
		}
		return r;
	}

	macro public static function includeFile(file: String): Expr {
		Context.registerModuleDependency(MODULE, file);
		final s: String = sys.io.File.getContent(file);
		return macro $v{s};
	}

	macro public static function includePath(path: String = '.'): Expr {
		final s: String = sys.FileSystem.absolutePath('$path/');
		return macro $v{s};
	}

	macro public static function includeFileFromCurrentDir(file: String): Expr {
		var f: String = Context.getPosInfos(Context.currentPos()).file;
		final i: Int = MathTools.cmax(f.lastIndexOf('\\'), f.lastIndexOf('/'));
		f = i != -1 ? '${f.substr(0, i)}/' : '';
		Context.registerModuleDependency(MODULE, f + file);
		final s: String = sys.io.File.getContent(f + file);
		return macro $v{s};
	}

	macro public static function includePathFromCurrentDir(path: String = '.'): Expr {
		var f: String = Context.getPosInfos(Context.currentPos()).file;
		final i: Int = MathTools.cmax(f.lastIndexOf('\\'), f.lastIndexOf('/'));
		f = i != -1 ? '${f.substr(0, i)}/' : '';
		final s: String = sys.FileSystem.absolutePath('${f + path}/');
		return macro $v{s};
	}

	macro public static function includeJson(file: String): Expr {
		Context.registerModuleDependency(MODULE, file);
		final s: String = sys.io.File.getContent(file);
		haxe.Json.parse(s); // check
		return macro haxe.Json.parse($v{s}); // todo: not parse on runtime
	}

	macro public static function includeJsonFromCurrentDir(file: String): Expr {
		var f: String = Context.getPosInfos(Context.currentPos()).file;
		final i: Int = MathTools.cmax(f.lastIndexOf('\\'), f.lastIndexOf('/'));
		f = i != -1 ? '${f.substr(0, i)}/' : '';
		Context.registerModuleDependency(MODULE, f + file);
		final s: String = sys.io.File.getContent(f + file);
		haxe.Json.parse(s); // check
		return macro haxe.Json.parse($v{s}); // todo: not parse on runtime
	}

	public static inline function parsePercent(s: String): Float {
		return s.indexOf('%') != -1 ? Std.parseFloat(s.substr(0, s.length - 1)) / 100 : Std.parseFloat(s);
	}

	public static inline function last(s: String): String return s.charAt(s.length - 1);

	public static inline function setLast(s: String, ch: String): String return last(s) != ch ? s + ch : s;

	public static function bigFirst(s: String): String return s.charAt(0).toUpperCase() + s.substr(1);

	public static function smallFirst(s: String): String return s.charAt(0).toLowerCase() + s.substr(1);

	public static function lines(s: String): Array<String> {
		var a: Array<String> = s.split('\r\n');
		if (a.length == 1) {
			a = s.split('\r');
			if (a.length == 1) a = s.split('\n');
		}
		return a;
	}

	public static function tabParser(s: String, ?tab: String): Dynamic {
		final a: Array<String> = s.split('\n');
		var name: String = @:nullSafety(Off) StringTools.trim(a.shift());
		if (a.length == 0) return name.trim();
		final section: Map<String, Dynamic> = [];
		var entry: Array<String> = [];
		final arr: Array<String> = [];
		for (e in a) {
			if (tab == null) tab = detectTab(e);
			if (tab != null && e.substr(0, tab.length) == tab) {
				entry.push(removeTab(e, tab));
			} else {
				var data: Null<Dynamic> = null;
				if (entry.length == 0) {
					data = e.trim();
					arr.push(name);
				} else {
					data = tabParser(entry.join('\n'), tab);
					section[name] = data;
					entry = [];
				}
				name = e.trim();
			}
		}
		if (arr.length > 0) {
			arr.push(name);
			return arr;
		}
		if (entry.length > 0) {
			final data: Dynamic = tabParser(entry.join('\n'), tab);
			section[name] = data;
		}
		return section;
	}

	public static function removeTab(s: String, ?tab: Null<String>): String {
		if (tab == null) tab = detectTab(s);
		return tab != null ? s.substr(tab.length) : s;
	}

	private static function detectTab(s: String): Null<String> {
		return (['    ', '		', '	', '  ', ' ']).find(t -> s.substr(0, t.length) == t);
	}

	public static function removeQuotes(s: String): String {
		final f: String = s.charAt(0);
		return f == '"' || f == "'" ? s.substring(1, s.length - 1) : s;
	}

	public static function betweenReplace(text: String, begin: String, end: String, value: String): Null<String> {
		var beginIndex: Int = text.indexOf(begin);
		if (beginIndex == -1) return null;
		beginIndex += begin.length;
		final beginData: String = text.substr(0, beginIndex);
		var endData: String = text.substr(beginIndex);
		endData = endData.substr(endData.indexOf(end));
		return beginData + value + endData;
	}

	#if (neko || nodejs || php)
	public static function betweenReplaceFile(file: String, begin: String, end: String, value: String): Void {
		if (sys.FileSystem.exists(file)) {
			final text: Null<String> = betweenReplace(sys.io.File.getContent(file), begin, end, value);
			if (text != null) sys.io.File.saveContent(file, text);
		}
	}
	#end

	public static function textLineLimit(text: String, len: Int): String {
		if (text.length <= len) {
			return text;
		} else {
			var l: Int = len;
			while (len > 0) {
				if (text.charAt(l) == ' ') return '${text.substr(0, l)}\n${text.substr(l + 1)}';
				l--;
			}
			return '${text.substr(0, len)}\n${text.substr(len)}';
		}
	}

	public static function ext(s: String): SPair<String> {
		final i: Int = s.lastIndexOf('.');
		return i == -1 ? new SPair(s, null) : new SPair(s.substr(0, i), s.substr(i + 1));
	}

	public static function addToStringsEnd(s: Array<String>, v: String): Array<String> return [ for (e in s) e + v ];

	public static function addToStringsBegin(s: Array<String>, v: String): Array<String> return [ for (e in s) v + e ];

	public static inline function quote(s: String, q: String = '"'): String return q + s + q;

	public static inline function singleQuote(s: String): String return quote(s, "'");

	public static inline function replaceInQuote(s: String, sub: String, by: String, q: String = '"'): String {
		return s.replace(quote(sub, q), quote(by, q));
	}

	public static inline function replaceInSingleQuote(s: String, sub: String, by: String): String {
		return s.replace(singleQuote(sub), singleQuote(by));
	}

	public static inline function charCount(s: String, char: String): Int {
		return charCodeCount(s, char.fastCodeAt(0));
	}

	public static function charCodeCount(s: String, char: Int): Int {
		var n: Int = 0;
		for (i in 0...s.length) if (s.charCodeAt(i) == char) n++;
		return n;
	}

	public static inline function ansiForeground(s: String, c: AnsiForeground): String return '\x1b[${c}m$s\x1b[${AnsiForeground.Default}m';

	public static inline function ansiUnderlined(s: String): String return '\x1b[4m$s\x1b[24m';

	public static function replaceXmlAttr(src: String, attr: String, newval: String): String {
		var i: Int = src.indexOf(attr);
		if (i == -1) return src;
		i += attr.length;
		final q1: String = '"';
		final q2: String = "'";
		var oq: Int = src.indexOf(q1, i);
		final oq2: Int = src.indexOf(q2, i);
		var q: Null<String>;
		if (oq2 != -1 && oq2 < oq) {
			oq = oq2;
			q = q2;
		} else {
			q = q1;
		}
		oq++;
		final cq: Int = src.indexOf(q, oq);
		return src.substring(0, oq) + newval + src.substring(cq);
	}

	public static inline function maxLength(a: String, b: String): Int return MathTools.cmax(a.length, b.length);

	public static inline function minLength(a: String, b: String): Int return MathTools.cmin(a.length, b.length);

	public static function getMaxLength(a: String, b: Int): Int return MathTools.cmax(a.length, b);

	public static function getMinLength(a: String, b: Int): Int return MathTools.cmin(a.length, b);

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function arrayMaxLength(a: Array<String>): Int return a.fold(getMaxLength, 0);

	#if (haxe_ver >= 4.2) extern #else @:extern #end
	public static inline function arrayMinLength(a: Array<String>): Int return a.fold(getMinLength, MathTools.MAX_INT);

	/**
	 * Checks a string contains b string symbols
	 */
	public static function checkSymbols(a: String, b: String): Bool {
		for (i in 0...a.length) if (b.indexOf(a.charAt(i)) == -1) return false;
		return true;
	}

	/**
	 * Strict checks a string contains b string symbols
	 */
	public static function strictCheckSymbols(a: String, b: String): Bool {
		for (i in 0...a.length) {
			var charIndex: Int = b.indexOf(a.charAt(i));
			if (charIndex == -1) return false;
			charIndex++;
			b = b.substr(0, charIndex - 1) + b.substr(charIndex);
		}
		return true;
	}

	/**
	 * String have only unique symbols
	 */
	public static function uniqueSymbols(s: String): Bool {
		var exists: String = '';
		for (i in 0...s.length) {
			final char: String = s.charAt(i);
			if (exists.indexOf(char) != -1) return false;
			exists += char;
		}
		return true;
	}

	/** Three-way exact order, to hand to `Array.sort` bare: a typed static, so hxcpp does not compare through `Dynamic`. */
	public static function compare(a: String, b: String): Int {
		return a < b ? -1 : a > b ? 1 : 0;
	}

}
