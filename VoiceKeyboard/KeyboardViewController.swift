//
//  KeyboardViewController.swift
//  VoiceKeyboard
//
//  Created by Алам Мамедов on 17.10.25.
//

import UIKit
import AVFoundation


class KeyboardViewController: UIInputViewController {

    private let recordButton = UIButton(type: .system)
    private let statusLabel = UILabel()
    private let activity = UIActivityIndicatorView(style: .medium)

    private let audioRecorder = AudioRecorder()

    private var isRecording = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()
    }

    private func setupUI() {
        view.backgroundColor = .secondarySystemBackground

        recordButton.translatesAutoresizingMaskIntoConstraints = false
        recordButton.setTitle("Hold to speak", for: .normal)
        recordButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        recordButton.backgroundColor = .systemBlue
        recordButton.tintColor = .white
        recordButton.layer.cornerRadius = 12
        recordButton.clipsToBounds = true
        recordButton.contentEdgeInsets = UIEdgeInsets(top: 16, left: 24, bottom: 16, right: 24)

        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.text = "Idle"
        statusLabel.textAlignment = .center
        statusLabel.font = UIFont.systemFont(ofSize: 12)
        statusLabel.textColor = .secondaryLabel

        activity.translatesAutoresizingMaskIntoConstraints = false
        activity.hidesWhenStopped = true

        view.addSubview(recordButton)
        view.addSubview(statusLabel)
        view.addSubview(activity)

        NSLayoutConstraint.activate([
            recordButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            recordButton.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -10),
            recordButton.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, multiplier: 0.9),

            statusLabel.topAnchor.constraint(equalTo: recordButton.bottomAnchor, constant: 8),
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            activity.centerYAnchor.constraint(equalTo: recordButton.centerYAnchor),
            activity.trailingAnchor.constraint(equalTo: recordButton.leadingAnchor, constant: -12)
        ])
    }

    private func setupActions() {
        recordButton.addTarget(self, action: #selector(handleTouchDown), for: .touchDown)
        recordButton.addTarget(self, action: #selector(handleTouchUp), for: .touchUpInside)
        recordButton.addTarget(self, action: #selector(handleTouchUp), for: .touchUpOutside)
        recordButton.addTarget(self, action: #selector(handleTouchUp), for: .touchCancel)
    }

    @objc private func handleTouchDown() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        startRecordingUI()
        requestMicrophoneAndStartRecording()
    }

    @objc private func handleTouchUp() {
        stopRecordingUI()
        stopRecordingAndProcess()
    }

    private func startRecordingUI() {
        isRecording = true
        statusLabel.text = "Recording..."
        animatePulsing(true)
        recordButton.backgroundColor = .systemRed
        activity.stopAnimating()
    }

    private func stopRecordingUI() {
        isRecording = false
        statusLabel.text = "Processing..."
        animatePulsing(false)
        recordButton.backgroundColor = .systemBlue
        activity.startAnimating()
    }

    private func doneProcessingUI(success: Bool) {
        activity.stopAnimating()
        if success {
            statusLabel.text = "Inserted text"
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.statusLabel.text = "Idle"
            }
        } else {
            statusLabel.text = "Error"
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.statusLabel.text = "Idle"
            }
        }
    }

    private func animatePulsing(_ on: Bool) {
        recordButton.layer.removeAnimation(forKey: "pulse")
        if on {
            let pulse = CABasicAnimation(keyPath: "transform.scale")
            pulse.toValue = 1.04
            pulse.duration = 0.6
            pulse.autoreverses = true
            pulse.repeatCount = .infinity
            recordButton.layer.add(pulse, forKey: "pulse")
        }
    }

    private func requestMicrophoneAndStartRecording() {
        let session = AVAudioSession.sharedInstance()
        switch session.recordPermission {
        case .undetermined:
            session.requestRecordPermission { granted in
                DispatchQueue.main.async {
                    if granted {
                        do {
                            try self.audioRecorder.startRecording()
                        } catch {
                            self.statusLabel.text = "Mic error"
                            self.doneProcessingUI(success: false)
                        }
                    } else {
                        self.statusLabel.text = "Mic denied"
                        self.doneProcessingUI(success: false)
                    }
                }
            }
        case .denied:
            statusLabel.text = "Mic denied"
            doneProcessingUI(success: false)
        case .granted:
            do {
                try audioRecorder.startRecording()
            } catch {
                self.statusLabel.text = "Mic error"
                doneProcessingUI(success: false)
            }
        @unknown default:
            statusLabel.text = "Mic error"
            doneProcessingUI(success: false)
        }
    }

    private func stopRecordingAndProcess() {
        audioRecorder.stopRecording()
        guard let fileURL = audioRecorder.lastFileURL else {
            doneProcessingUI(success: false)
            return
        }

        NetworkManager.shared.uploadAudioFile(fileURL: fileURL) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let transcribedText):
                    self.textDocumentProxy.insertText(transcribedText)
                    self.doneProcessingUI(success: true)
                case .failure(let error):
                    print("Upload error: \(error)")
                    self.doneProcessingUI(success: false)
                }
                try? FileManager.default.removeItem(at: fileURL)
            }
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
       
    }
}
