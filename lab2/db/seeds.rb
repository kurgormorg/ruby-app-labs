module DemoSeeds
  def self.load(db)
    data = {
      companies: [
        { id: 1, name: 'MoGo', location: 'New York' },
        { id: 2, name: 'Wirkkle', location: 'London' },
        { id: 3, name: 'Artesis', location: 'Saint-Petersburg' },
        { id: 4, name: 'BuildEmpire', location: 'London' }
      ],
      geeks: [
        { id: 1, name: 'Mike', stack: 'Sinatra React' },
        { id: 2, name: 'Alex', stack: 'Ruby React' },
        { id: 3, name: 'Martha', stack: 'Rails' },
        { id: 4, name: 'Juri', stack: 'Java' }
      ],
      jobs: [
        { id: 1, name: 'Sinatra React', company_id: 1, place: 'Remote' },
        { id: 2, name: 'Ruby React', company_id: 2, place: 'Contract' },
        { id: 3, name: 'React', company_id: 3, place: 'Remote' },
        { id: 4, name: 'Node React', company_id: 1, place: 'Permanent' },
        { id: 5, name: 'Ruby on Rails', company_id: 4, place: 'Remote' },
        { id: 6, name: 'Node', company_id: 4, place: 'Permanent' },
        { id: 7, name: 'Javascript CSS HTML', company_id: 4, place: 'Permanent' },
        { id: 8, name: 'Jira', company_id: 2, place: 'Remote' },
        { id: 11, name: "'C++'", company_id: 2, place: 'Contract' }
      ],
      applies: [
        { id: 1, read: true, invited: false, job_id: 1, geek_id: 1 },
        { id: 2, read: false, invited: false, job_id: 2, geek_id: 3 },
        { id: 3, read: true, invited: true, job_id: 1, geek_id: 2 },
        { id: 4, read: false, invited: false, job_id: 3, geek_id: 1 },
        { id: 5, read: false, invited: false, job_id: 5, geek_id: 2 },
        { id: 6, read: true, invited: true, job_id: 2, geek_id: 4 }
      ]
    }

    db.transaction do
      data.each do |table, rows|
        rows.each { |row| db[table].insert_conflict(target: :id).insert(row) }
        db.reset_primary_key_sequence(table)
      end
    end
  end
end
