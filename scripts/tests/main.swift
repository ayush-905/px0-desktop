import Foundation

// Checks how px0's startup lines are read; run with scripts/test.sh.
var failures = 0

func check<T: Equatable>(_ actual: T?, _ expected: T?, _ name: String) {
    if actual == expected {
        print("ok    \(name)")
    } else {
        failures += 1
        print("FAIL  \(name): got \(String(describing: actual)), expected \(String(describing: expected))")
    }
}

// Both formats: px0 0.1.19 and earlier keep the colon, 0.1.20 drops it.
check(Px0Session.field("url", in: "url:       http://127.0.0.1:52344/"), "http://127.0.0.1:52344/", "field with colon")
check(Px0Session.field("url", in: "url        http://127.0.0.1:52344/"), "http://127.0.0.1:52344/", "field without colon")
check(Px0Session.field("url", in: "url\thttp://127.0.0.1:52344/"), "http://127.0.0.1:52344/", "field after a tab")
check(Px0Session.field("PR", in: "PR         #123 Fix the login redirect"), "#123 Fix the login redirect", "PR field without colon")
check(Px0Session.field("workspace", in: "workspace  /Users/me/code/app"), "/Users/me/code/app", "workspace field without colon")

// Lines that only start with the key.
check(Px0Session.field("url", in: "urlx"), nil, "longer word")
check(Px0Session.field("url", in: "url:"), nil, "colon and no value")
check(Px0Session.field("url", in: "url   "), nil, "spaces and no value")
check(Px0Session.field("PR", in: "PRs are fetched with gh"), nil, "PR as a prefix")

// The tab only becomes ready on an http(s) address.
check(Px0Session.readyURL(in: "url:  http://127.0.0.1:52344/"), URL(string: "http://127.0.0.1:52344/"), "ready with colon")
check(Px0Session.readyURL(in: "url   http://127.0.0.1:52344/"), URL(string: "http://127.0.0.1:52344/"), "ready without colon")
check(Px0Session.readyURL(in: "url   https://px0.example/"), URL(string: "https://px0.example/"), "ready on https")
check(Px0Session.readyURL(in: "url could not be reached"), nil, "error line starting with url")
check(Px0Session.readyURL(in: "url   127.0.0.1:52344"), nil, "address with no scheme")
check(Px0Session.readyURL(in: "url   ftp://127.0.0.1/"), nil, "other scheme")

print(failures == 0 ? "All passed" : "\(failures) failed")
exit(failures == 0 ? 0 : 1)
