struct Todo: Codable, Identifiable {
    let id: Int
    var title: String
    var isDone = false
}

enum TodoError: Error {
    case emptyTitle
    case notFound(id: Int)
}

struct TodoList: Codable {
    var items: [Todo] = []

    mutating func add(title: String) throws {
        // 1. 제목이 비어 있으면 emptyTitle
        guard !title.isEmpty else { throw TodoError.emptyTitle }
        // 2. 새 id는 기존 id 중 가장 큰 값 + 1 (비어 있으면 1)
        let newId = (items.map(\.id).max() ?? 0) + 1
        // 3. items에 추가
        items.append(Todo(id: newId, title: title))
    }

    mutating func complete(id: Int) throws {
        // 1. 해당 id가 없으면 notFound
        guard let index = items.firstIndex(where: { $0.id == id }) else { throw TodoError.notFound(id: id) }
        // 2. isDone을 true로 변경
        items[index].isDone = true
    }

    mutating func remove(id: Int) throws {
        guard let index = items.firstIndex(where: { $0.id == id }) else { throw TodoError.notFound(id: id) }
        items.remove(at: index)
    }
}