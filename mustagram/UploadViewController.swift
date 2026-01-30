//
//  UploadViewController.swift
//  mustagram
//
//  Created by mustafa kara on 30.06.2025.
//

import UIKit
import Firebase
import FirebaseStorage
import FirebaseAuth

class UploadViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationBarDelegate, UINavigationControllerDelegate{
    
    @IBOutlet weak var textTF: UITextField!
    @IBOutlet weak var imageView: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        imageView.isUserInteractionEnabled = true
        let gestureRecognier = UITapGestureRecognizer(target: self, action: #selector(chooseImage))
        imageView.addGestureRecognizer(gestureRecognier)
        //let gestureRecognierTwo = UITapGestureRecognizer(target: self, action: #selector(closeKeyboard))
        //imageView.addGestureRecognizer(gestureRecognierTwo)
        
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        chooseImage()
    }
    
   // @objc func closeKeyboard() {
   //   view.endEditing(true)
   // }
    
    @IBAction func shareClick(_ sender: Any) {
        
        let storage = Storage.storage()
        let storageReference = storage.reference()
        
        let mediaFolder = storageReference.child("media")
        
        
        if let data = imageView.image?.jpegData(compressionQuality: 0.6) {
            let uuid = UUID().uuidString
            let imageReference = mediaFolder.child("\(uuid).jpg")
            imageReference.putData(data, metadata: nil) { (storagemetadata, error) in
                if error != nil {
                    showErrorMessage(title: "Error!", message: error?.localizedDescription ?? "An error occurred, please try again.")
                } else {
                    imageReference.downloadURL { (url, error) in
                        if error == nil {
                            
                            let imageUrl = url?.absoluteString
                            if let imageUrl = imageUrl {
                                
                                let firestoreDatabase = Firestore.firestore()
                                
                                let firestorePost = ["gorselurl" : imageUrl, "yorum" : self.textTF.text!, "email": Auth.auth().currentUser!.email, "tarih": FieldValue.serverTimestamp()] as [String : Any]
                                
                                firestoreDatabase.collection("Post").addDocument(data: firestorePost) {
                                    (error) in
                                    if error != nil {
                                        showErrorMessage(title: "Error!", message: error?.localizedDescription ?? "An error occurred, please try again.")
                                    } else {
                                        self.imageView.image = UIImage(systemName: "plus.app")
                                        self.textTF.text = ""
                                        self.tabBarController?.selectedIndex = 0
                                    }
                                }
                                
                            }
                        }
                    }
                }
            }
            
        }
            
        
        
    func showErrorMessage(title: String, message: String) {
            
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let okButton = UIAlertAction(title: "Ok", style: .default)
        alert.addAction(okButton)
        self.present(alert, animated: true)
        
    }
        
    }
    
    @objc func chooseImage(){
        let pickerController = UIImagePickerController()
        pickerController.delegate = self
        pickerController.sourceType = .photoLibrary
        pickerController.allowsEditing = true
        present(pickerController, animated: true, completion: nil)
        
        view.endEditing(true)
        
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        imageView.image = info [.editedImage] as? UIImage
        self.dismiss(animated: true, completion: nil)
    }
    
}
