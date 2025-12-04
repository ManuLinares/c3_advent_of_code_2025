module day1;
import std;

struct State {
    int current_pos;
    int zero_count;
}

fn void part1_strategy(State* state, char direction, int dist_div_100, int dist_mod_100)
{
    if (direction == 'L')
    {
        state.current_pos = (state.current_pos - dist_mod_100 + 100) % 100;
    }
    else // 'R'
    {
        state.current_pos = (state.current_pos + dist_mod_100) % 100;
    }
    if (state.current_pos == 0) state.zero_count++;
}

fn void part2_strategy(State* state, char direction, int dist_div_100, int dist_mod_100)
{
    int start_pos = state.current_pos;
    state.zero_count += dist_div_100;
    if (direction == 'L')
    {
        if (start_pos > 0 && dist_mod_100 >= start_pos) state.zero_count++;
        state.current_pos = (start_pos - dist_mod_100 + 100) % 100;
    }
    else // 'R'
    {
        if (start_pos + dist_mod_100 >= 100) state.zero_count++;
        state.current_pos = (start_pos + dist_mod_100) % 100;
    }
}

alias Strategy = fn void(State* state, char direction, int dist_div_100, int dist_mod_100);
fn State run_common(String contents, Strategy strategy)
{
    State state = { .current_pos = 50, .zero_count = 0 };
    usz i = 0;
    while (i < contents.len)
    {
        char direction = contents[i];
        int distance = 0;
        for (i++; i < contents.len && contents[i] >= '0' && contents[i] <= '9'; i++) distance = distance * 10 + (contents[i] - '0');
        strategy(&state, direction, distance / 100, distance % 100);
        if (i < contents.len && contents[i] == '\n') i++;
    }
    return state;
}

fn int part1(String contents)
{
    io::print("--- Day 1: Secret Entrance (Part 1) --- ");

    long start = $$sysclock();

    int current_pos = 50;
    State final_state = run_common(contents, &part1_strategy);
    long end = $$sysclock();

    io::printf("Clock cycles used: %s. ", (end - start));
    io::printfn("The dial landed on 0 a total of %d times. The password is: %d", final_state.zero_count, final_state.zero_count);
    assert(final_state.zero_count == 1007);
	return 0;
}

fn int part2(String contents) {
    io::print("--- Day 1: Secret Entrance (Part 2) --- ");

    long start = $$sysclock();
    State final_state = run_common(contents, &part2_strategy);
    long end = $$sysclock();

    io::printf("Clock cycles used: %s. ", (end - start));
    io::printfn("The dial pointed at 0 a total of %d times. The password is: %d", final_state.zero_count, final_state.zero_count);
    assert(final_state.zero_count == 5820);
    return 0;
}