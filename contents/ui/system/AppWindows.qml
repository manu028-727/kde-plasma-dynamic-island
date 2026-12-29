import QtQuick
import org.kde.taskmanager as TaskManager

// Finds the window of an application, by the name of its desktop file. The list of windows is
// only there while somebody asks, since it changes all the time.
Item {
    id: windows

    function ask(app, question) {
        if (app.length === 0)
            return false;

        const tasks = list.createObject(windows);
        let answer = false;
        for (let row = 0; row < tasks.count && !answer; ++row) {
            const index = tasks.makeModelIndex(row);
            if (String(tasks.data(index, TaskManager.AbstractTasksModel.AppId) ?? "").replace(/\.desktop$/, "") === app)
                answer = question(tasks, index);

        }
        tasks.destroy();
        return answer;
    }

    function has(app) {
        return ask(app, () => true);
    }

    function activate(app) {
        return ask(app, (tasks, index) => {
            tasks.requestActivate(index);
            return true;
        });
    }

    Component {
        id: list

        TaskManager.TasksModel {
            groupMode: TaskManager.TasksModel.GroupDisabled
        }
    }
}
