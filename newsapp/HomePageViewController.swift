//
//  HomePageViewController.swift
//  newsapp
//
//  Created by  Arvind on 05/09/25.
//
struct Article: Decodable {
    let source: Source?
        let author: String?
        let title: String?
        let description: String?
        let url: String?
        let urlToImage: String?
        let publishedAt: String?
        let content: String?
}
struct NewsResponse: Decodable {
    let status: String
    let totalResults: Int
    let articles: [Article]
}
struct Source: Decodable {
    let id: String?
    let name: String?
}
struct Category: Decodable {
    let name: String
    let apiQuery: String
    var isSelected: Bool
}

import UIKit
import Foundation

class HomePageViewController: UIViewController ,UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout,UITableViewDelegate,UITableViewDataSource,UITextFieldDelegate{
    var selectedFromDate: Date?
    var article: Article?
    var articles : [Article] = []
    var category : [Category] = [Category(name: "All", apiQuery: "general", isSelected: true),
    Category(name: "Science", apiQuery: "science", isSelected: false),
    Category(name: "Health", apiQuery: "health", isSelected: false),
    Category(name: "Culture", apiQuery: "entertainment", isSelected: false),
    Category(name: "Business", apiQuery: "business", isSelected: false),
    Category(name: "Technology", apiQuery: "technology", isSelected: false)]
    
    
    @IBOutlet weak var filterButton: UIButton!
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var newsTableView: UITableView!
    @IBOutlet weak var categoryCollectionView: UICollectionView!
    @IBOutlet weak var newsCollectionView: UICollectionView!
    @IBOutlet weak var searchBarView: UIView!
    override func viewDidLoad() {
        super.viewDidLoad()

        newsCollectionView.delegate = self
        newsCollectionView.dataSource = self
        
        if let layout = newsCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                layout.scrollDirection = .horizontal
            }
        categoryCollectionView.dataSource = self
        categoryCollectionView.delegate = self
        newsCollectionView.showsHorizontalScrollIndicator = false
        categoryCollectionView.showsHorizontalScrollIndicator = false

        if let layout = categoryCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.scrollDirection = .horizontal
        }
        searchTextField.delegate=self
        newsTableView.dataSource=self
        newsTableView.delegate=self
        searchTextField.clearButtonMode = .whileEditing

        searchBarView.layer.borderWidth = 1
        searchBarView.clipsToBounds = true
        fetchData(for:"general")
        // Do any additional setup after loading the view.
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()

        if let query = textField.text, !query.isEmpty {
            searchArticles(query: query)
        }

        return true
    }
    func searchArticles(query: String, fromDate: Date? = nil) {
        let apiKey = "6c3627f8b3e546e0b6834a615eda8908"
        let queryEncoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        
        var urlString = "https://newsapi.org/v2/everything?q=\(queryEncoded)&from=2025-08-06&sortBy=publishedAt&apiKey=\(apiKey)"
        if let fromDate = fromDate {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let fromDateString = formatter.string(from: fromDate)
            urlString += "&from=\(fromDateString)"
        }
        
        guard let url = URL(string: urlString) else {
            print("Invalid search URL")
            return
        }

        print(" Search URL: \(url.absoluteString)")

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Search error:", error.localizedDescription)
                return
            }

            guard let data = data else {
                print("No data received for search")
                return
            }

            do {
                let result = try JSONDecoder().decode(NewsResponse.self, from: data)
                DispatchQueue.main.async {
                    self.articles = result.articles
                    self.newsTableView.reloadData()
                    self.newsCollectionView.reloadData()
                }
            } catch {
                print("Search decode error:", error.localizedDescription)
            }
        }.resume()
    }


    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        let text = (currentText as NSString).replacingCharacters(in: range, with: string)
        if text.count >= 3 {
            searchArticles(query: text)
        } else if text.isEmpty {
            fetchData(for: "general")
        }

        return true
    }


    func fetchData(for category : String) {
        let apikey = "6c3627f8b3e546e0b6834a615eda8908"
        var urlstring: String

            if category.lowercased() == "general" {
                urlstring = "https://newsapi.org/v2/top-headlines?country=us&apiKey=\(apikey)"
            } else {
                urlstring = "https://newsapi.org/v2/top-headlines?country=us&category=\(category)&apiKey=\(apikey)"
            }
    
    guard let url = URL (string:urlstring) else{
        print("URL not found!")
        return
    }
    let task = URLSession.shared.dataTask(with: url) { (data, response, error) in
        if let error = error {
            print("Error: \(error)")
            return
        }
        guard let data = data else {
            print("No data found")
            return
        }
        if let jsonString = String(data: data, encoding: .utf8) {
                   print(" RAW JSON:\n\(jsonString)")
               }
        do {
            let response = try JSONDecoder().decode(NewsResponse.self, from: data)
            DispatchQueue.main.async {
                self.articles = response.articles
                self.newsCollectionView.reloadData()
                self.newsTableView.reloadData()
            }
        }catch{
            print("Decoding error:", error.localizedDescription)
        }
    }
    task.resume()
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

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == categoryCollectionView{
            return category.count
        }
        print("Article.count:\(articles.count)")
        return articles.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == categoryCollectionView {
                    let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath) as! CategoryCollectionViewCell
                    let categories = category[indexPath.item]
                    cell.configure(with: categories)
                    return cell
        }
        let article = articles[indexPath.item]
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "NewsCardCollectionViewCell", for: indexPath) as! NewsCardCollectionViewCell
        let fullTitle = article.title ?? "No Title"
        let limitedTitle = getFirstWords(from: fullTitle, wordLimit: 6)
        cell.titleLabel.text = limitedTitle
        cell.authorLabel.text = article.author ?? "Unknown"
        cell.newsImage.image = nil
        if let imageURL = URL(string: article.urlToImage ?? "") {
            loadImage(from: imageURL, into: cell.newsImage)
        }
        return cell
    }
    
    func getFirstWords(from text: String, wordLimit: Int) -> String {
        let words = text.split(separator: " ")
        if words.count <= wordLimit {
            return text
        }
        let limitedWords = words.prefix(wordLimit)
        return limitedWords.joined(separator: " ") + "..."
    }

    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == categoryCollectionView {
                let category = category[indexPath.item]
                let label = UILabel()
                label.text = category.name
                label.sizeToFit()
                let width = label.frame.width + 32
                return CGSize(width: width, height: 40)
            } else {
                
                return CGSize(width: 250, height: 250)
            }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == categoryCollectionView {
            
            for i in 0..<category.count {
                category[i].isSelected = (i == indexPath.item)
            }
            collectionView.reloadData()
            let selectedCategory = category[indexPath.item]
            fetchData(for: selectedCategory.apiQuery)
        } else {
            // news card tapped
            let selectedArticle = articles[indexPath.item]
            openDescription(for: selectedArticle)
        }
    }


    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return articles.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let article = articles[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: "newsTableViewCell", for: indexPath) as! newsTableViewCell

            let fullTitle = article.title ?? "No Title"
            let limitedTitle = getFirstWords(from: fullTitle, wordLimit: 4)
            cell.titleLabel.text = limitedTitle
            cell.authorLabel.text = article.author ?? "Unknown"
            cell.categoryLabel.text = article.source?.name ?? "Source"
            cell.timeLabel.text = formatDate(article.publishedAt)

            if let urlString = article.urlToImage, let url = URL(string: urlString) {
                loadImage(from: url, into: cell.newsImage)
            } else {
                cell.newsImage.image = nil
            }

            return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("Cell is tapped!")
        let selectedArticle = articles[indexPath.row]
        openDescription(for: selectedArticle)
    }
    func openDescription(for article: Article) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let descriptionVC = storyboard.instantiateViewController(withIdentifier: "NewsDescriptionViewController") as? NewsDescriptionViewController {
            descriptionVC.article = article
            navigationController?.pushViewController(descriptionVC, animated: true)
        }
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

    @IBAction func filterButtonTapped(_ sender: Any) {
        showdatafilter()
    }
    func showdatafilter(){
        let alert = UIAlertController(title: "Select Date Range", message: nil, preferredStyle: .actionSheet)
            
            let options: [(String, Int, Calendar.Component)] = [
                ("Last 1 Day", -1, .day),
                ("Last 1 Month", -1, .month),
                ("Last 6 Months", -6, .month)
            ]
            
            for (label, value, component) in options {
                alert.addAction(UIAlertAction(title: label, style: .default, handler: { _ in
                    self.applyDateFilter(value: value, component: component, label: label)
                }))
            }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
            if let popoverController = alert.popoverPresentationController {
                popoverController.sourceView = filterButton
                popoverController.sourceRect = filterButton.bounds
            }
            
            present(alert, animated: true, completion: nil)
    }
    func applyDateFilter(value: Int, component: Calendar.Component, label: String) {
        let now = Date()
        let fromDate = Calendar.current.date(byAdding: component, value: value, to: now)
        
        if let query = searchTextField.text, !query.isEmpty {
            searchArticles(query: query, fromDate: fromDate)
        } else {
            showAlert(title: "Error !", message: "No search query. You may choose to fetch default news.")
            
        }
    }
func showAlert(title: String, message: String) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "OK", style: .default))
        present(alertController, animated: true)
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
