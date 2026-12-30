export RUBY=ruby PYTHONDONTWRITEBYTECODE=1
git config --global --add safe.directory '*'
B=/boule/artifacts/dist-musl-arm64/boule
cd /boule
case $1 in
capi) BOULE="$B run" exec python3 /kit/capi.py;;
suite) BOULE=$B BOULE_C_COMPILER=/kit/files exec python3 test/gems/run.py;;
esac
# The archive comes from a server here, so its checksum is compared with SUMS
cd /tmp; failed=0
python3 -m http.server 8099 --bind 127.0.0.1 --directory /kit/served >/tmp/server.log 2>&1 &
sleep 1; export BOULE_C_COMPILER_URL=http://127.0.0.1:8099
$B gem install msgpack 2>&1 | tail -5 # so that only one downloads the archive
try() { # GEM CODE EXPECTED
  $B gem install $1 >/tmp/$1.log 2>&1; o=$($B -e "$2" 2>&1)
  if [ "$o" = "$3" ]; then echo "ok   $1 $(cat $HOME/.local/share/gem/boule/*/extensions/*/*/$1-*/gem_make.out | grep '^Compiled to' | sort -u | tr '\n' ' ')"
  else echo "FAIL $1: $o"; tail -20 /tmp/$1.log; echo $1 >>/tmp/failed; fi
}
try msgpack 'require "msgpack"; p MessagePack.unpack([1,{"a"=>2.5}].to_msgpack)' '[1, {"a" => 2.5}]'
try nokogiri 'require "nokogiri"; p Nokogiri::HTML("<p class=x>hi").at_css("p.x").text' '"hi"' & N=$!
try bcrypt 'require "bcrypt"; p BCrypt::Password.create("a", cost: 4) == "a"' true
try racc 'require "racc/parser"; p Racc::Parser::Racc_Runtime_Type' '"c"'
try sqlite3 'require "sqlite3"; p SQLite3::Database.new(":memory:").execute("select 1+1")' '[[2]]'
try nio4r 'require "nio"; p NIO::Selector.new.backend.class' Symbol
try puma 'require "puma"; require "puma/puma_http11"; p Puma::HttpParser.new.class' Puma::HttpParser
try pg 'require "pg"; p PG.library_version > 100000' true
try mysql2 'require "mysql2"; p Mysql2::Client.info[:version].class' String
try snappy 'require "snappy"; p Snappy.inflate(Snappy.deflate("abc" * 10)).size' 30
wait $N
$B gem uninstall bcrypt -a -x >/dev/null 2>&1; export BOULE_C_EXTENSIONS=native
try bcrypt 'require "bcrypt"; p BCrypt::Password.create("a", cost: 4) == "a"' true
echo "downloads of the archive: $(grep -c 'GET.* 200' /tmp/server.log)"
[ ! -e /tmp/failed ]
