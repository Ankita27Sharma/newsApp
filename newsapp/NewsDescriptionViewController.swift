//
//  NewsDescriptionViewController.swift
//  newsapp
//
//  Created by  Arvind on 06/09/25.
//

import UIKit

class NewsDescriptionViewController: UIViewController {
    var article : Article?
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var authorLabekl: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var newsImage: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()

        guard let article = article else { return }

            titleLabel.text = article.title ?? "No Title"
            authorLabekl.text = article.author ?? "Unknown Author"
            timeLabel.text = formatDate(article.publishedAt)
            descriptionTextView.text = article.description ?? "No description available"

            if let urlString = article.urlToImage, let url = URL(string: urlString) {
                loadImage(from: url, into: newsImage)
            } else {
                newsImage.image = nil
            }
        // Do any additional setup after loading the view.
    }
    func loadImage(from url: URL, into imageView: UIImageView) {
        URLSession.shared.dataTask(with: url) { data, _, _ in
            if let data = data {
                DispatchQueue.main.async {
                    imageView.image = UIImage(data: data)
                }
            }
        }.resume()
    }
    func formatDate(_ isoString: String?) -> String {
        guard let isoString = isoString else { return "N/A" }

        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        var publishedDate: Date?
        if let date = isoFormatter.date(from: isoString) {
            publishedDate = date
        } else {
            isoFormatter.formatOptions = [.withInternetDateTime]
            publishedDate = isoFormatter.date(from: isoString)
        }

        guard let date = publishedDate else { return "Unknown" }

        let now = Date()
        let secondsAgo = Int(now.timeIntervalSince(date))

        let minute = 60
        let hour = 60 * minute
        let day = 24 * hour

        if secondsAgo < minute {
            return "\(secondsAgo) seconds ago"
        } else if secondsAgo < hour {
            return "\(secondsAgo / minute) minutes ago"
        } else if secondsAgo < day {
            return "\(secondsAgo / hour) hours ago"
        } else {
            return "\(secondsAgo / day) days ago"
        }
    }

    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
