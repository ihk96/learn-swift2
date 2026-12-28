import Foundation

struct TodoStore {
    let fileURL: URL

    func load() throws -> TodoList {
        // 1. 파일이 없으면 빈 TodoList 반환
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return TodoList() }
        //    힌트: FileManager.default.fileExists(atPath: fileURL.path)
        // 2. 파일을 읽어 디코딩한 결과 반환
        let data = try Data(contentsOf: fileURL)
        let list = try JSONDecoder().decode(TodoList.self, from: data)
        return list
    }

    func save(_ list: TodoList) throws {
        // 인코딩해서 파일에 쓰기
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(list)
        try data.write(to: fileURL, options: .atomic)
    }
}