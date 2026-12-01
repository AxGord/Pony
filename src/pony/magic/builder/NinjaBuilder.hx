package pony.magic.builder;

import haxe.macro.Expr.ExprDef;
import haxe.macro.Expr.Position;
#if macro
import haxe.macro.ComplexTypeTools;
import haxe.macro.Expr;
import haxe.macro.Context;
import haxe.macro.Type;
import pony.macro.Tools;

using haxe.macro.Tools;
#end

/**
 * NinjaBuilder
 * @author AxGord <axgord@gmail.com>
 */
class NinjaBuilder {

	macro public static function build(): Array<Field> {
		final fields: Array<Field> = Context.getBuildFields();

		final vars: Array<String> = [];
		var ninjaCreate: Bool = false;

		for (field in fields) switch field.kind {
			case FVar(_): vars.push(field.name);
			case FFun(_) if (field.name == 'ninjaCreate'): ninjaCreate = true;
			case _:
		}

		final used: Array<String> = [];

		for (field in fields) switch field.kind {
			case FFun(fun) if (check(field)):
				for (e in extract(fun.expr)) switch e.expr {
					case EBinop(OpAssign, { expr: EConst(CIdent(s)), pos: _ }, _) if (vars.indexOf(s) != -1): used.push(s);
					case _:
				}
			case _:
		}

		for (field in fields) switch field.kind {
			case FFun(fun) if (check(field)):
				final a: Array<haxe.macro.Expr> = extract(fun.expr);
				switch Context.getLocalType().toComplexType() {
					case TPath(p):
						final nowUsed = [];
						final na = [];
						for (e in a) switch e.expr {
							case EBinop(OpAssign, { expr: EConst(CIdent(s)), pos: _ }, e2) if (used.indexOf(s) != -1):
								final e1: { pos: Position, expr: ExprDef } = {
									expr: EField({ expr: EConst(CIdent('__obj__')), pos: e2.pos }, s),
									pos: e2.pos
								};
								na.push(macro $e1 = $e2);
								nowUsed.push(s);
							case _:
								na.push(e);
						}
						na.unshift(if (ninjaCreate)
							macro var __obj__ = ninjaCreate()
						else
							macro var __obj__ = new $p());
						for (u in used) if (nowUsed.indexOf(u) == -1) {
							final e1: { pos: Position, expr: ExprDef } = {
								expr: EField({ expr: EConst(CIdent('__obj__')), pos: field.pos }, u),
								pos: field.pos
							};
							final e2: { pos: Position, expr: ExprDef } = {
								expr: EField({ expr: EConst(CIdent('this')), pos: field.pos }, u),
								pos: field.pos
							};
							na.push(macro $e1 = $e2);
						}
						na.push(macro return __obj__);
						fun.expr = { expr: EBlock(na), pos: field.pos };
					case _:
						throw 'error';
				}

			case _:
		}

		return fields;
	}

	#if macro
	private static function check(field: Field): Bool return Tools.checkMeta(field.meta, [':n', 'n', ':ninja', 'ninja']);

	private static function extract(e: Expr): Array<Expr> return switch e.expr {
		case EBlock(a): a;
		case _: [e];
	};
	#end

}
