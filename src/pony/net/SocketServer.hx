package pony.net;

/**
 * SocketServer
 * @author AxGord <axgord@gmail.com>
 */
#if (!js || nodejs)
import haxe.io.BytesOutput;

class SocketServer #if nodejs extends pony.net.nodejs.SocketServer #elseif cs extends pony.net.cs.SocketServer  #elseif (neko || hl) extends pony.net.neko.SocketServer  #else extends pony.net.SocketServerBase #end
		#if !flash implements ISocketServer #end {

	#if !flash

	public function new(host: String = '0.0.0.0', port: Int, isWithLength: Bool = true, maxSize: Int = 1024) {
		super(host, port);
		this.isWithLength = isWithLength;
		this.maxSize = maxSize;
	}
	#end

	public inline function sendString(data: String): Void {
		final bo: BytesOutput = new BytesOutput();
		bo.writeString(data);
		send(bo);
	}

	override public function destroy(): Void {
		if (opened)
			super.destroy();
		else if (onOpen != null)
			onOpen << destroy;
	}

}
#end
