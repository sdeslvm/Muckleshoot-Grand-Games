import Foundation
import SwiftUI

struct MuckleshootEntryScreen: View {
    @StateObject private var loader: MuckleshootWebLoader

    init(loader: MuckleshootWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            MuckleshootWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                MuckleshootProgressIndicator(value: percent)
            case .failure(let err):
                MuckleshootErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                MuckleshootOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct MuckleshootProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            MuckleshootLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct MuckleshootErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct MuckleshootOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
