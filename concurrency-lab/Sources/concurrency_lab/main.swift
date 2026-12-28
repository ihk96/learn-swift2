// func fetchName() async throws -> String {
//     try await Task.sleep(for: .seconds(1))
//     return "인혁"
// }

// func fetchTodoCount() async throws -> Int {
//     try await Task.sleep(for: .seconds(2))
//     return 3
// }

// func loadSummary() async throws -> String {
//     async let name = fetchName()
//     async let count = fetchTodoCount()
//     return try await "\(name)님, 할 일 \(count)개"
// }

// let start = ContinuousClock.now
// print(try await loadSummary())
// print("걸린 시간: \(ContinuousClock.now - start)")
// ------------------------
// func countdown(from start: Int) async throws {
//     for n in (1...start).reversed() {
//         print(n)
//         try await Task.sleep(for: .seconds(1))
//     }
//     print("발사!")
// }

// let task = Task { try await countdown(from: 5)}

// try await Task.sleep(for: .seconds(2.5))
// task.cancel()

// do {
//     try await task.value
// } catch is CancellationError {
//     print("취소됨")
// }

// ------------------------

// func fetchTitle(id: Int) async throws -> String {
//     try await Task.sleep(for: .seconds(4 - id))
//     return "글 \(id)"
// }

func fetchAll(ids: [Int]) async throws -> [String] {
    try await withThrowingTaskGroup(of: (Int, String).self) { group in 
        for id in ids {
            group.addTask { (id, try await fetchTitle(id: id) ) }
        }
        var titlesByID: [Int: String] = [:]
        for try await (id, title) in group {
            titlesByID[id] = title
        }
        return ids.map { titlesByID[$0]! }
    }
}

// print(try await fetchAll(ids: [1, 2, 3]))

// -------------

enum FetchError: Error { case invalidID }

func fetchTitle(id: Int) async throws -> String {
    guard id > 0 else { throw FetchError.invalidID }
    try await Task.sleep(for: .seconds(1))
    return "글 \(id)"
}


actor TitleCache {
    private var tasks: [Int: Task<String, Error>] = [:]

    func title(id: Int) async throws -> String {
        if let task = tasks[id] {
            return try await task.value
        }

        let task = Task {
            print("요청 \(id)")
            return try await fetchTitle(id: id)
        }
        tasks[id] = task   // 확인부터 저장까지 await가 없음
        
        do {
            return try await task.value
        } catch {
            tasks[id] = nil
            throw error
        }
    }
}

func testRetry() async {
    let cache = TitleCache()
    _ = try? await cache.title(id: 0)
    _ = try? await cache.title(id: 0)
}

// await testRetry()
// -------------------------------


enum LoadState {
    case loading
    case success([String])
    case failure(String)
}


@MainActor
final class TitleListModel {
    private(set) var state: LoadState = .loading

    func load(ids: [Int]) async {
        state = .loading
        do {
            let titles = try await fetchAll(ids: ids)
            state = .success(titles)
        } catch {
            state = .failure("\(error)")
        }
    }
}

let model = TitleListModel()

await model.load(ids: [1, 2, 3])
print(model.state)

await model.load(ids: [0])
print(model.state)