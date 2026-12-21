import AVFoundation
import Observation

/// Reads a text aloud. Tests use a silent voice instead of the device voice.
@MainActor
protocol SpeechVoice: AnyObject {
    /// Called when a text was read to its end, not when it was stopped.
    var onFinish: (() -> Void)? { get set }
    func speak(_ text: String)
    func stop()
}

/// Reads one name, or all of them one after another (Android: NamesPlayer).
/// Android uses CC0 Ogg recordings, which iOS cannot play natively.
@MainActor
@Observable
final class NameSpeech {
    static let hasArabicVoice = AVSpeechSynthesisVoice(language: "ar-SA") != nil

    /// The name that is being read.
    private(set) var currentID: Int?
    private(set) var isPlayingAll = false

    @ObservationIgnored private var queue: ArraySlice<AllahName> = []
    @ObservationIgnored private let makeVoice: @MainActor () -> SpeechVoice
    /// Created with the first name, because a view may build this object without using it.
    @ObservationIgnored private lazy var voice: SpeechVoice = {
        let created = makeVoice()
        created.onFinish = { [weak self] in self?.finished() }
        return created
    }()

    init(makeVoice: @escaping @MainActor () -> SpeechVoice = { DeviceVoice() }) {
        self.makeVoice = makeVoice
    }

    /// Reads one name and ends "Dhagayso dhammaan".
    func speak(_ name: AllahName) {
        isPlayingAll = false
        queue = []
        read(name)
    }

    func playAll(_ names: [AllahName]) {
        guard !names.isEmpty else { return }
        queue = names[...]
        isPlayingAll = true
        readNext()
    }

    func stop() {
        guard currentID != nil else { return }
        reset()
        voice.stop()
    }

    private func read(_ name: AllahName) {
        currentID = name.id
        voice.speak(name.arabic)
    }

    private func readNext() {
        if let name = queue.popFirst() { read(name) } else { reset() }
    }

    private func finished() {
        if isPlayingAll { readNext() } else { reset() }
    }

    private func reset() {
        queue = []
        isPlayingAll = false
        currentID = nil
    }
}

/// The Arabic voice of the device, a little slower than usual.
@MainActor
final class DeviceVoice: NSObject, SpeechVoice {
    var onFinish: (() -> Void)?
    private let synthesizer = AVSpeechSynthesizer()
    private var current: AVSpeechUtterance?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String) {
        synthesizer.stopSpeaking(at: .immediate)
        // Media playback, so the names are heard even when the ring switch is on silent, as on Android.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "ar-SA")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.75
        utterance.postUtteranceDelay = 0.4
        current = utterance
        synthesizer.speak(utterance)
    }

    func stop() {
        current = nil
        synthesizer.stopSpeaking(at: .immediate)
        endSession()
    }

    private func finished(_ id: ObjectIdentifier) {
        // A text that was replaced in the meantime must not move the list on.
        guard let current, ObjectIdentifier(current) == id else { return }
        self.current = nil
        onFinish?()
        if self.current == nil { endSession() }
    }

    /// Lets music of other apps return to its normal volume.
    private func endSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}

extension DeviceVoice: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.finished(id) }
    }
}
