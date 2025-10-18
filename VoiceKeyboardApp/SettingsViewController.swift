//
//  SettingsViewController.swift
//  VoiceKeyboardApp
//
//  Created by Алам Мамедов on 17.10.25.
//
import UIKit

class SettingsViewController: UIViewController {
    
    private let apiKeyField: UITextField = {
        let t = UITextField()
        t.placeholder = "Enter Groq Whisper API Key"
        t.borderStyle = .roundedRect
        t.translatesAutoresizingMaskIntoConstraints = false
        return t
    }()

    private let saveButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Save API Key to Shared Container", for: .normal)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private let instructionsLabel: UILabel = {
        let l = UILabel()
        l.numberOfLines = 0
        l.text = "1) Enter API key\n2) Add keyboard in Settings → Keyboard → Add New Keyboard → VoiceKeyboard\n3) Enable Allow Full Access for the keyboard."
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        view.addSubview(apiKeyField)
        view.addSubview(saveButton)
        view.addSubview(instructionsLabel)

        NSLayoutConstraint.activate([
            apiKeyField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            apiKeyField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            apiKeyField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            saveButton.topAnchor.constraint(equalTo: apiKeyField.bottomAnchor, constant: 12),
            saveButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            instructionsLabel.topAnchor.constraint(equalTo: saveButton.bottomAnchor, constant: 20),
            instructionsLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            instructionsLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])

        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)

        if let key = SharedSettings.getAPIKey() {
            apiKeyField.text = key
        }
    }

    @objc private func saveTapped() {
        guard let key = apiKeyField.text, !key.isEmpty else {
            let alert = UIAlertController(title: "Error", message: "API key empty", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        SharedSettings.saveAPIKey(key)
        let alert = UIAlertController(title: "Saved", message: "API key saved to shared container.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
