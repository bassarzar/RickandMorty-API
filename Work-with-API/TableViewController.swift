import UIKit
import Alamofire
import SwiftyJSON
import SVProgressHUD

class TableViewController: UITableViewController, UISearchBarDelegate {

    var array = [Character]()

    override func viewDidLoad() {
        super.viewDidLoad()

        let search = UISearchController()
        search.searchBar.delegate = self
        search.searchBar.placeholder = "Search character"

        navigationItem.searchController = search
        navigationItem.hidesSearchBarWhenScrolling = false

        fetchCharacters()
    }

    func fetchCharacters() {
        let url = URL(string: "https://rickandmortyapi.com/api/character")!

        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data else { return }

            if let json = try? JSON(data: data) {
                let response = CharacterResponse(json: json)
                self.array = response.results

                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
            }
        }.resume()
    }

    func searchCharacter(_ name: String) {
        guard !name.isEmpty else { return }

        let query = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name
        let url = "https://rickandmortyapi.com/api/character/?name=\(query)"

        SVProgressHUD.show()
        AF.request(url).responseData { response in
            SVProgressHUD.dismiss()

            guard
                response.response?.statusCode == 200,
                let data = response.data
            else {
                self.array.removeAll()
                self.tableView.reloadData()
                return
            }

            let json = JSON(data)
            let characters = json["results"].arrayValue.map { Character(json: $0) }

            self.array = characters
            self.tableView.reloadData()
        }
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let text = searchBar.text else { return }
        searchCharacter(text)
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        fetchCharacters()
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return array.count
    }

    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell",
                                                 for: indexPath) as! TableViewCell
        cell.setData(character: array[indexPath.row])
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "ViewController")
        as! ViewController
        vc.character = array[indexPath.row]
        navigationController?.pushViewController(vc, animated: true)
    }

    override func tableView(_ tableView: UITableView,
                            heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 144
    }
}
