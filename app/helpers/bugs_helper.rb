module BugsHelper
    def priority_badge(bug)
        tag.span bug.priority.humanize, class: "badge priority-#{bug.priority}"
    end

    def status_badge(bug)
        tag.span bug.status.humanize, class: "badge status-#{bug.status}"
    end

    def plain_priority_bage(bug)
        tag.span bug.priority.humanize, class: "badge"
    end

end
