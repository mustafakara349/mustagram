//
//  UsernameViewController.swift
//  mustagram
//
//  Created by mustafa kara on 4.07.2025.
//

import UIKit
import FirebaseFirestore
import Firebase
import FirebaseAuth
import FirebaseStorage


class UsernameViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationBarDelegate, UINavigationControllerDelegate {

    @IBOutlet weak var usernameTF: UITextField!
    @IBOutlet weak var feedbackTF: UILabel!
    @IBOutlet weak var ppImageView: UIImageView!
    @IBOutlet weak var ppLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        ppImageView.isUserInteractionEnabled = true
        let gestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(choosePp))
        ppImageView.addGestureRecognizer(gestureRecognizer)

    }
    
    
    @objc func choosePp() {
        let pickerConttroller = UIImagePickerController()
        pickerConttroller.delegate = self
        pickerConttroller.sourceType = .photoLibrary
        pickerConttroller.allowsEditing = true
        present(pickerConttroller, animated: true)
        view.endEditing(true)
    }
    
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        ppImageView.image = info[.editedImage] as? UIImage
        self.dismiss(animated: true, completion: nil)
        
    }
    
    @IBAction func chooseClick(_ sender: Any) {
        
        guard let username = usernameTF.text, !username.isEmpty else {
            self.feedbackTF.textColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
            self.feedbackTF.text = "Cannot be left blank!"
                return
            }
        
        guard username.count >= 5 else {
            self.feedbackTF.textColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
            self.feedbackTF.text = "Username must be at least 5 characters."
            return
        }
        
            checkUsernameAvailability(username) { isAvailable in
                if isAvailable {
                    self.saveUsername(username: username )
                } else {
                    self.feedbackTF.textColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
                    self.feedbackTF.text = "This username cannot be taken."
                }
            }
    }
    
    func uploadProfilePicture(completion: @escaping (String?) -> Void) {
        let storage = Storage.storage()
        let storageRef = storage.reference().child("profile_pictures")
        
        let imageToUpload: UIImage = ppImageView.image ?? UIImage(systemName: "person.crop.circle")!
        
        guard let imageData = imageToUpload.jpegData(compressionQuality: 0.6) else {
                print("Error converting image to JPEG")
                completion(nil)
                return
            }
            
            let uuid = UUID().uuidString
            let imageRef = storageRef.child("\(uuid).jpg")
            
            imageRef.putData(imageData, metadata: nil) { (_, error) in
                if let error = error {
                    print("Upload error: \(error.localizedDescription)")
                    completion(nil)
                } else {
                    imageRef.downloadURL { url, error in
                        if let error = error {
                            print("URL error: \(error.localizedDescription)")
                            completion(nil)
                        } else {
                            completion(url?.absoluteString)
                        }
                    }
                }
            }
    }

    
    
    func checkUsernameAvailability(_ username: String, completion: @escaping (Bool) -> Void) {
        
        let firestore = Firestore.firestore()
        firestore.collection("Usernames").whereField("username", isEqualTo: username).getDocuments { (snapshot, error) in
            if let error = error {
                print("Error checking username: \(error.localizedDescription)")
                completion(false)
            } else {
                completion(snapshot?.documents.isEmpty == true)
            }
        }
    }
    
    
    func saveUsername(username: String) {
        
        guard let email = Auth.auth().currentUser?.email else { return }
        
        let firestore = Firestore.firestore()
        let uid = Auth.auth().currentUser!.uid
        
        uploadProfilePicture { ppUrl in
            let userData: [String: Any] = [
                "email": email,
                "username": username,
                "ppurl": ppUrl ?? ""
            ]
            
            firestore.collection("Usernames").document(uid).setData(userData) { error in
                if let error = error {
                    print("Error saving username: \(error.localizedDescription)")
                } else {
                    print("Username saved successfully")
                    self.performSegue(withIdentifier: "toFeedVC", sender: nil)
                }
            }
        }
        
        
    }
    
}
