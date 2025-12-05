module advent_of_code;
import std;
import curl;
import day1, day2;

const int YEAR = 2025;

fn usz write_callback(char* ptr, usz size, usz nmemb, void* userdata)
{
    usz real = size * nmemb;
    ((DString*)userdata).append(ptr[:real]);
    return real;
}

fn String? get_input_for_day(int day, String[] args)
{
    String file_path = string::tformat("inputs/day%d_input.txt", day);
    String? contents = (String)io::file::load(mem, file_path);
    if (catch err = contents)
    {
        io::printfn("Info: Could not read %s: %s. Trying to fetch from adventofcode.com...", file_path, err);

        if (args.len < 2)
        {
            io::printfn("Please provide your session cookie as the first argument to %s", args[0]);
            os::exit(1);
        }
        String session_cookie = args[1];
        
        DString* data = mem::new(DString);
        data.init(mem);
        Curl* c = curl::easy_init();
        String url = string::tformat("https://adventofcode.com/%d/day/%d/input", YEAR, day);
        curl::easy_setopt(c, curl::CURLOPT_URL, url.ptr);
        curl::easy_setopt(c, curl::CURLOPT_WRITEFUNCTION, &write_callback);
        curl::easy_setopt(c, curl::CURLOPT_WRITEDATA, data);
        curl::easy_setopt(c, curl::CURLOPT_COOKIE, string::tformat("session=%s", session_cookie));
        curl::easy_perform(c);
        curl::easy_cleanup(c);

        if (data.len() == 0) {
            io::printfn("Error: Could not fetch %s", url.ptr);
            data.free();
            return "Nope";
        }

        if (catch err_write = io::file::save(file_path, data.str_view()))
        {
            io::printfn("Warning: could not write cache file %s: %s", file_path, err_write);
        }
        return data.str_view();
    }
    return contents;
}

fn int main(String[] args)
{

	String? day1_input = get_input_for_day(1, args);
	if (try day1_input) {
		day1::part1(day1_input);
		day1::part2(day1_input);
	}

	String? day2_input = get_input_for_day(2, args);
	if (try day2_input) {
		day2::part1(day2_input);
		day2::part2(day2_input);
	}

	// day2::run(args); // Will be updated later
	return 0;
}
