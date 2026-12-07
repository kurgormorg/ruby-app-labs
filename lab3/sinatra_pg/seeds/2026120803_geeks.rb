Sequel.seed(:development, :test) do
  def run
    DB[:geeks].insert(name: "Mike", stack: "Sinatra React", resume: true)
    DB[:geeks].insert(name: "Alex", stack: "Ruby React", resume: true)
    DB[:geeks].insert(name: "Martha", stack: "Rails", resume: false)
    DB[:geeks].insert(name: "Juri", stack: "Java", resume: true)
  end
end
