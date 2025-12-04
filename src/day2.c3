module day2;
import std;

alias RangeLong = Range{long};
alias ListRangeLong = List{Range{long}};

fn long calculate_sum_for_ids(ListRangeLong* ranges, List{long}* ids)
{
    // 1. Merge ranges (assumes ranges are pre-sorted)
    ListRangeLong merged_ranges; merged_ranges.tinit(ranges.len());
    if (ranges.len() > 0)
    {
        merged_ranges.push((*ranges)[0]);
        for (usz i = 1; i < ranges.len(); i++)
        {
            RangeLong* last = &merged_ranges[^1];
            if ((*ranges)[i].start <= last.end)
            {
                if ((*ranges)[i].end > last.end) last.end = (*ranges)[i].end;
            }
            else 
            {
                merged_ranges.push((*ranges)[i]);
            }
        }
    }

    // 2. Sum IDs that fall into the merged ranges
    long total_sum = 0;
    long[] id_array = ids.array_view();
    foreach (RangeLong r : merged_ranges)
    {
        // Find the index of the first ID that is >= r.start
        usz start_idx = sort::binarysearch(id_array, r.start, fn int(long* a, long* b) => (*a > *b) ? 1 : ((*a < *b) ? -1 : 0));
        
        // Sum all IDs from start_idx that are within the range
        for (usz i = start_idx; i < id_array.len && id_array[i] <= r.end; i++)
        {
            total_sum += id_array[i];
        }
    }
    return total_sum;
}

fn int part1(String contents)
{
    io::print("--- Day 2: Gift Shop (Part 1) --- ");
    long start_time = $$sysclock();
    
    ListRangeLong ranges; ranges.tinit(); defer ranges.free();
    foreach (String range_str : contents.trim().tsplit(","))
    {
        String[] parts = range_str.tsplit("-");
        if (parts.len == 2) ranges.push({parts[0].to_long()!!, parts[1].to_long()!!});
    }
    sort::quicksort(&ranges, fn int(RangeLong* a, RangeLong* b) => (a.start > b.start) ? 1 : ((a.start < b.start) ? -1 : 0));
    long max_range_val = 0;
    foreach(RangeLong r : ranges) {
        if (r.end > max_range_val) max_range_val = r.end;
    }

    List{long} ids; ids.tinit(1024); defer ids.free();
    long power_of_10 = 10;
    for (long k = 1;  ; k++)
    {
        if (k == power_of_10) power_of_10 *= 10;
        long id = k * power_of_10 + k;
        if (id > max_range_val) break;
        ids.push(id);
    }

    long total_sum = calculate_sum_for_ids(&ranges, &ids);
    long end_time = $$sysclock();
    io::printf("Clock cycles used: %s. ", (end_time - start_time));
    io::printfn("The number of invalid IDs is: %d", total_sum);
    assert(total_sum == 40055209690);
	return 0;
}

fn int part2(String contents)
{
    io::print("--- Day 2: Gift Shop (Part 2) --- ");
    long start_time = $$sysclock();

    ListRangeLong ranges; ranges.tinit(); defer ranges.free();
    foreach (String range_str : contents.trim().tsplit(","))
    {
        String[] parts = range_str.tsplit("-");
        if (parts.len == 2) ranges.push({parts[0].to_long()!!, parts[1].to_long()!!});
    }
    sort::quicksort(&ranges, fn int(RangeLong* a, RangeLong* b) => (a.start > b.start) ? 1 : ((a.start < b.start) ? -1 : 0));
    long max_range_val = 0;
    foreach(RangeLong r : ranges) {
        if (r.end > max_range_val) max_range_val = r.end;
    }

    HashSet{long} unique_ids; unique_ids.tinit(1024);
    for (long k = 1; ; k++)
    {
        long p10 = 10;
        while (p10 <= k) {
            p10 *= 10;
        }
        
        if (k > max_range_val / p10) break;

        long id = k * p10 + k;
        while (id <= max_range_val && id > 0)
        {
            unique_ids.add(id);
            if (p10 > long.max / id) break;
            id = id * p10 + k;
        }
    }

    List{long} ids; ids.init_with_array(tmem, unique_ids.values(tmem));
    sort::quicksort(&ids, fn int(long* a, long* b) => (*a > *b) ? 1 : ((*a < *b) ? -1 : 0));

    long total_sum = calculate_sum_for_ids(&ranges, &ids);
    long end_time = $$sysclock();
    io::printf("Clock cycles used: %s. ", (end_time - start_time));
    io::printfn("The number of invalid IDs is: %d", total_sum);
    assert(total_sum == 50857215650);
	return 0;
}