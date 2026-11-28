class HowardHinnantDate < Formula
  desc     "Date and time library based on the C++11/14/17 <chrono> header"
  homepage "https://github.com/HowardHinnant/date"
  url      "https://github.com/HowardHinnant/date/archive/refs/tags/v3.0.6.tar.gz"
  sha256   "19f393877190e346ecbded5df4bbbb9bbfcc5aa57008becafeaacf5ea32d210b"
  license  "MIT"
  head     "https://github.com/HowardHinnant/date.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/cdalvaro/homebrew-tap/releases/download/howard-hinnant-date-3.0.6"
    sha256 cellar: :any, arm64_golden_gate: "8cf52877218d1e2ebd287559082bf31158b21f4300bd048e779e5c4f4c54a79e"
    sha256 cellar: :any, arm64_tahoe:       "1868c58ba131526e588e49cd45e71b3a1ea450e422b93614969ddccaa1b8eead"
    sha256 cellar: :any, arm64_sequoia:     "666b882f51b642133735fb9a2a1d793ffb570336b180f130bab74277302c0ffc"
    sha256 cellar: :any, x86_64_linux:      "9616f675b07e02571b33a694c7bb3079d573f587937e9ae12cd5d5fc6625cf34"
  end

  option "without-string-view", "Disable C++ string view"

  depends_on "cmake" => :build

  def install
    custom_args = [
      "-DENABLE_DATE_TESTING=OFF",
      "-DUSE_SYSTEM_TZ_DB=ON",
      "-DBUILD_SHARED_LIBS=ON",
      "-DBUILD_TZ_LIB=ON",
    ]

    disable_string_view = build.with?("string-view") ? "OFF" : "ON"
    custom_args << "-DDISABLE_STRING_VIEW=#{disable_string_view}"

    system "cmake", "-S", ".", "-B", ".", *std_cmake_args, *custom_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~EOS
      #include "date/tz.h"
      #include <iostream>
      int main() {
        auto t = date::make_zoned(date::current_zone(), std::chrono::system_clock::now());
        std::cout << t << std::endl;
      }
    EOS
    system ENV.cxx, "test.cpp", "-std=c++1y", "-L#{lib}", "-ldate-tz", "-o", "test"
    system "./test"
  end
end
