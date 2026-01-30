//
// Post.swift
// mustagram
//
// Created by mustafa kara on 1.07.2025.
//
import Foundation

class Post {
    
    var username : String
    var comment : String
    var imageUrl : String
    let date: Date
    var ppUrl : String?
    
    init(email : String, comment : String, imageUrl : String, date : Date, ppUrl : String?) {
        self.username = email
        self.comment = comment
        self.imageUrl = imageUrl
        self.date = date
        self.ppUrl = ppUrl
    }
}
