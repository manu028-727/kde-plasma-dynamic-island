const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

// Runs one of the widget's JavaScript files, and the ones it imports, without Qt or Plasma.
function load(file, globals = {}) {
    const context = { console, ...globals };
    const source = fs.readFileSync(path.join(__dirname, '../contents/ui', file), 'utf8')
        .replace(/^\.pragma library$/m, '')
        // QML gives constants to whoever imports the file, a context doesn't.
        .replace(/^const (?=\w+ = )/gm, 'var ')
        .replace(/^\.import "(.+)" as (\w+)$/gm, (line, imported, name) => {
            context[name] = load(path.join(path.dirname(file), imported), globals);
            return '';
        });
    vm.createContext(context);
    vm.runInContext(source, context);
    return context;
}

// Values made in the other context have their own prototypes, which deepEqual minds.
const plain = (value) => JSON.parse(JSON.stringify(value));

module.exports = { load, plain };
