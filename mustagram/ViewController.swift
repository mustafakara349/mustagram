//
//  ViewController.swift
//  mustagram
//
//  Created by mustafa kara on 30.06.2025.
//

import UIKit
import Firebase
import FirebaseAuth

class ViewController: UIViewController {

    @IBOutlet weak var emailTF: UITextField!
    
    @IBOutlet weak var passwordTF: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }

    @IBAction func loginClick(_ sender: Any) {
        
        if emailTF.text != "" && passwordTF.text != "" {
            Auth.auth().signIn(withEmail: emailTF.text!, password: passwordTF.text!) {
                (authdataresult, error) in
                if error != nil {
                    self.errorMessage(titleInput: "Error!", messageInput: error?.localizedDescription ?? "An error occurred, please try again.")
                } else {
                    self.performSegue(withIdentifier: "toFeedVC", sender: nil)
                }
            }
        } else {
            self.errorMessage(titleInput: "Error!", messageInput: "Please enter your username and password.")
        }
        
        
    }
    
    @IBAction func signupClick(_ sender: Any) {
        
        if let email = emailTF.text, !email.isEmpty,
            let password = passwordTF.text, !password.isEmpty {
                    
            Auth.auth().createUser(withEmail: email, password: password) { (authdataresult, error) in
                if let error = error {
                    self.errorMessage(titleInput: "Error!", messageInput: error.localizedDescription)
                } else {
                    
                    print("The user has been successfully registered. UID: \(Auth.auth().currentUser?.uid ?? "Null")")
                    self.performSegue(withIdentifier: "toUsernameVC", sender: nil)
                }
            }
        } else {
            // E-posta veya şifre boşsa hata mesajı göster
            errorMessage(titleInput: "Error!", messageInput: "Please enter your email and password.")
        }
    }
    
    func errorMessage(titleInput: String, messageInput: String) {
        
        let alert = UIAlertController(title: titleInput, message: messageInput, preferredStyle: .alert)
        let okButton = UIAlertAction(title: "OK", style: .default, handler: nil)
        alert.addAction(okButton)
        self.present(alert, animated: true, completion: nil)
        
    }
}

