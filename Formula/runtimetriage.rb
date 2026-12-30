class Runtimetriage < Formula
  desc "Compare Python and Node.js requirements with local tools and GitHub Actions"
  homepage "https://github.com/CristianFPS101/RuntimeTriage"
  url "https://github.com/CristianFPS101/RuntimeTriage/archive/refs/tags/v0.1.0-beta.2.tar.gz"
  version "0.1.0-beta.2"
  sha256 "13f1758c603ccba7807184dc40ba352c8ed592ac842f97e7864fd253458c63b9"
  license "MIT"

  depends_on "go" => :build

  def install
    system "go", "build", *std_go_args, "./cmd/runtimetriage"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/runtimetriage version")
    (testpath/"package.json").write '{"engines":{"node":">=20 <23"}}'
    (testpath/".nvmrc").write "18\n"
    assert_match "JS003", shell_output("#{bin}/runtimetriage scan --summary --no-color", 1)
  end
end
