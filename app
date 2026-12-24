# PROGRAM 9 – Passport Local Strategy

```javascript
var createError = require('http-errors');
var express = require('express');
var path = require('path');
var cookieParser = require('cookie-parser');
var logger = require('morgan');

var session = require('express-session');
var passport = require('passport');
var LocalStrategy = require('passport-local').Strategy;

var indexRouter = require('./routes/index');
var usersRouter = require('./routes/users');

var app = express();

passport.use(new LocalStrategy(
    function(username, password, done) {
        if (username === 'student' && password === '1234') {
            return done(null, { id: 1, username: 'student' });
        } else {
            return done(null, false);
        }
    }
));

passport.serializeUser(function(user, done) {
    done(null, user.id);
});

passport.deserializeUser(function(id, done) {
    if (id === 1) {
        done(null, { id: 1, username: 'student' });
    } else {
        done(null, false);
    }
});

app.set('views', path.join(__dirname, 'views'));
app.set('view engine', 'jade');

app.use(logger('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: false }));
app.use(cookieParser());

app.use(session({
    secret: 'fsd-secret-key',
    resave: false,
    saveUninitialized: false
}));

app.use(passport.initialize());
app.use(passport.session());

app.use(express.static(path.join(__dirname, 'public')));

app.post('/login',
    passport.authenticate('local'),
    function(req, res) {
        res.send('Login Successful! Welcome ' + req.user.username);
    }
);

app.use('/', indexRouter);
app.use('/users', usersRouter);

app.get('/profile', function(req, res) {
    if (req.isAuthenticated()) {
        res.send('<h2>Welcome ' + req.user.username +
            '</h2><p>Login Successful!</p><a href="/logout">Logout</a>');
    } else {
        res.redirect('/login');
    }
});

app.get('/logout', function(req, res, next) {
    req.logout(function(err) {
        if (err) {
            return next(err);
        }
        res.redirect('/login');
    });
});

app.use(function(req, res, next) {
    next(createError(404));
});

app.use(function(err, req, res, next) {
    res.locals.message = err.message;
    res.locals.error = req.app.get('env') === 'development' ? err : {};
    res.status(err.status || 500);
    res.render('error');
});

module.exports = app;
```

---

# PROGRAM 10 – Role-Based Routing

```javascript
var createError = require('http-errors');
var express = require('express');
var path = require('path');
var cookieParser = require('cookie-parser');
var logger = require('morgan');

var indexRouter = require('./routes/index');
var usersRouter = require('./routes/users');

var app = express();

app.set('views', path.join(__dirname, 'views'));
app.set('view engine', 'jade');

app.use(logger('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: false }));
app.use(cookieParser());

app.use(express.static(path.join(__dirname, 'public')));

app.use('/', indexRouter);
app.use('/users', usersRouter);

function checkRole(role) {
    return function(req, res, next) {
        if (req.headers.role === role) {
            next();
        } else {
            res.status(403).send('Access Denied');
        }
    };
}

app.get('/user', checkRole('user'), function(req, res) {
    res.send('Welcome User');
});

app.get('/admin', checkRole('admin'), function(req, res) {
    res.send('Welcome Admin');
});

app.use(function(req, res, next) {
    next(createError(404));
});

app.use(function(err, req, res, next) {
    res.locals.message = err.message;
    res.locals.error = req.app.get('env') === 'development' ? err : {};
    res.status(err.status || 500);
    res.render('error');
});

module.exports = app;
```

---

# PROGRAM 11 – Traditional Server-Based Session Management

```javascript
var createError = require('http-errors');
var express = require('express');
var path = require('path');
var cookieParser = require('cookie-parser');
var logger = require('morgan');

var session = require('express-session');

var indexRouter = require('./routes/index');
var usersRouter = require('./routes/users');

var app = express();

app.set('views', path.join(__dirname, 'views'));
app.set('view engine', 'jade');

app.use(logger('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: false }));
app.use(cookieParser());

app.use(session({
    secret: 'mySecretKey',
    resave: false,
    saveUninitialized: true
}));

app.use(express.static(path.join(__dirname, 'public')));

app.use('/', indexRouter);
app.use('/users', usersRouter);

app.get('/login', function(req, res) {
    req.session.username = 'student';
    res.send('Login Successful. Session Created');
});

app.get('/profile', function(req, res) {
    if (req.session.username) {
        res.send('Welcome ' + req.session.username);
    } else {
        res.send('Please Login First');
    }
});

app.get('/logout', function(req, res) {
    req.session.destroy(function(err) {
        if (err) {
            return res.send('Error in Logout');
        }
        res.send('Logout Successful. Session Destroyed');
    });
});

app.use(function(req, res, next) {
    next(createError(404));
});

app.use(function(err, req, res, next) {
    res.locals.message = err.message;
    res.locals.error = req.app.get('env') === 'development' ? err : {};
    res.status(err.status || 500);
    res.render('error');
});

module.exports = app;
```

---

# PROGRAM 12 – JWT-Based Secure Session Management

```javascript
var createError = require('http-errors');
var express = require('express');
var path = require('path');
var cookieParser = require('cookie-parser');
var logger = require('morgan');

var jwt = require('jsonwebtoken');

var indexRouter = require('./routes/index');
var usersRouter = require('./routes/users');

var app = express();

var JWT_SECRET = 'myJWTSecretKey';

app.set('views', path.join(__dirname, 'views'));
app.set('view engine', 'jade');

app.use(logger('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: false }));
app.use(cookieParser());

app.use(express.static(path.join(__dirname, 'public')));

app.use('/', indexRouter);
app.use('/users', usersRouter);

app.post('/login', function(req, res) {

    var username = req.body.username;
    var password = req.body.password;

    if (username === 'student' && password === '1234') {

        var token = jwt.sign(
            { username: username },
            JWT_SECRET,
            { expiresIn: '1h' }
        );

        res.json({
            message: 'Login Successful',
            token: token
        });

    } else {
        res.status(401).send('Invalid Username or Password');
    }
});

function verifyToken(req, res, next) {

    var authHeader = req.headers['authorization'];

    var token = authHeader && authHeader.split(' ')[1];

    if (!token) {
        return res.status(401).send('Access Denied. Token Missing');
    }

    jwt.verify(token, JWT_SECRET, function(err, decoded) {

        if (err) {
            return res.status(403).send('Invalid or Expired Token');
        }

        req.user = decoded;
        next();
    });
}

app.get('/profile', verifyToken, function(req, res) {
    res.send('Welcome ' + req.user.username);
});

app.use(function(req, res, next) {
    next(createError(404));
});

app.use(function(err, req, res, next) {
    res.locals.message = err.message;
    res.locals.error = req.app.get('env') === 'development' ? err : {};
    res.status(err.status || 500);
    res.render('error');
});

module.exports = app;
```
