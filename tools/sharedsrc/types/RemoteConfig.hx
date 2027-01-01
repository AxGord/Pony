package types;

enum RemoteCommand {
	Get(file: String);
	Send(file: String);
	Exec(command: String);
	Command(command: String);
}

typedef RemoteConfig = {
	> BAConfig,
	host: String,
	port: Int,
	key: String,
	commands: Array<RemoteCommand>
}
