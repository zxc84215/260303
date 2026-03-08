//
//  ContentView.swift
//  260303
//
//  Created by 114-2Workshop11 on 2026/3/3.
//

import SwiftUI
import AVFoundation

struct ContentView: View {
    @State private var targetNumber = Int.random(in: 1...100)
    @State private var userInput = ""
    @State private var message = "請輸入 1~100 之間的數字來猜！"
    @State private var guessCount = 0
    @State private var lastGuess: Int? = nil
    @State private var minRange: Int = 1
    @State private var maxRange: Int = 100
    @FocusState private var textFieldIsFocused: Bool
    @State private var audioPlayer: AVAudioPlayer? = nil
    
    private var maxDistance: Double { 99.0 }
    private var distance: Double {
        guard let lastGuess else { return maxDistance }
        return abs(Double(lastGuess - targetNumber))
    }
    private var progress: Double {
        let p = 1.0 - min(distance, maxDistance) / maxDistance
        return lastGuess == nil ? 0 : p
    }
    
    private var backgroundColor: Color {
        guard let lastGuess else { return Color.blue }
        if distance == 0 { return Color.green }
        else if distance <= 2 { return Color.red }
        else if distance <= 5 { return Color.orange }
        else if distance <= 15 { return Color.yellow }
        else { return Color.blue }
    }
    
    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.5), value: backgroundColor)
            Image("Image1")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .opacity(0.5)
            VStack(spacing: 20) {
                Text("猜數字遊戲")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)
                Text("目前可猜區間：\(minRange) ~ \(maxRange)")
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .bold()
                if distance == 0 {
                    Text("Correct! 恭喜你猜對了！")
                        .foregroundColor(.white)
                        .bold()
                } else {
                    Text(message)
                        .foregroundColor(.white)
                        .bold()
                    VStack(spacing: 4) {
                        ZStack(alignment: .leading) {
                            Capsule()
                                .frame(height: 18)
                                .foregroundColor(Color.white.opacity(0.2))
                            Capsule()
                                .frame(width: max(10, progress * 220), height: 18)
                                .foregroundColor(.white)
                                .overlay(
                                    Capsule().strokeBorder(Color.white, lineWidth: 1)
                                )
                                .animation(.easeInOut(duration: 0.5), value: progress)
                        }
                        .frame(maxWidth: 220)
                    }
                }
                HStack {
                    TextField("你的猜測", text: $userInput)
                        .keyboardType(.numberPad)
                        .frame(width: 100)
                        .textFieldStyle(.roundedBorder)
                        .focused($textFieldIsFocused)
                    Button(action: {
                        submitGuess()
                    }) {
                        Text("猜！")
                            .font(.body)
                            .foregroundColor(.white)
                            .bold()
                            .padding(.horizontal, 20)
                    }
                    .buttonStyle(.plain)
                    .overlay(
                        Capsule().stroke(Color.white, lineWidth: 3)
                    )
                    .clipShape(Capsule())
                }
                Text("已猜次數：\(guessCount)")
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .bold()
                Button("重新開始") {
                    startNewGame()
                    textFieldIsFocused = true
                }
                .padding(.top)
                .foregroundColor(.white)
                .bold()
            }
            .padding()
            .onAppear { textFieldIsFocused = true }
        }
    }
    
    private func submitGuess() {
        guard let guess = Int(userInput), guess >= 1, guess <= 100 else {
            message = "請輸入 1~100 之間的有效整數！"
            userInput = ""
            return
        }
        lastGuess = guess
        guessCount += 1
        if guess < targetNumber {
            message = "再大一點！"
            minRange = max(minRange, guess + 1)
            playSound(named: "小鼓", fileExtension: "mp3")
        } else if guess > targetNumber {
            message = "再小一點！"
            maxRange = min(maxRange, guess - 1)
            playSound(named: "小鼓", fileExtension: "mp3")
        } else {
            message = "恭喜你猜對了！答案是 \(targetNumber)。共猜了 \(guessCount) 次。"
            playSound(named: "歡声", fileExtension: "mp3")
        }
        userInput = ""
    }
    
    private func startNewGame() {
        targetNumber = Int.random(in: 1...100)
        userInput = ""
        message = "請輸入 1~100 之間的數字來猜！"
        guessCount = 0
        lastGuess = nil
        minRange = 1
        maxRange = 100
    }
    
    private func playSound(named soundName: String, fileExtension: String = "mp3") {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("AVAudioSession 設定失敗: \(error)")
        }
        guard let url = Bundle.main.url(forResource: soundName, withExtension: fileExtension) else {
            print("找不到音效檔案：\(soundName).\(fileExtension)，請確認檔名與副檔名完全符合，且檔案已加入專案。")
            return
        }
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            print("播放音效：\(soundName).\(fileExtension) 成功")
        } catch {
            print("音效播放失敗: \(error)")
        }
    }
}

#Preview {
    ContentView()
}

