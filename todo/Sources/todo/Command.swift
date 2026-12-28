enum CommandError: Error {
    case missingArgument
    case invalidID(String)
    case unknown(String)
}

enum Command {
    case list
    case add(title: String)
    case done(id: Int)
    case remove(id: Int)

    init(arguments: [String]) throws {
        guard let name = arguments.first else {
            self = .list
            return
        }
        switch name {
        case "list":
            self = .list
        case "add": 
            guard arguments.count > 1 else {
                throw CommandError.missingArgument
            }
            self = .add(title: arguments[1])
        case "done":
            guard arguments.count > 1 else {
                throw CommandError.missingArgument
            }
            guard let id = Int(arguments[1]) else {
                throw CommandError.invalidID(arguments[1])
            }
            self = .done(id: id)
        case "remove":
            guard arguments.count > 1 else {
                throw CommandError.missingArgument
            }
            guard let id = Int(arguments[1]) else {
                throw CommandError.invalidID(arguments[1])
            }
            self = .remove(id: id)
        default:
            throw CommandError.unknown(name)
        }
    }
}