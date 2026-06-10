using Combinatorics, Multisets, OrderedCollections

@isdefined(DiscreteFactor) || include(string(@__DIR__, "/factors.jl"))

"""
	buckets(f::DiscreteFactor, args::Vector{DiscreteRV})::Dict

Build buckets for the factor `f` while considering only a subset `args`
of the arguments of `f`.
"""
function buckets(f::DiscreteFactor, args::Vector{DiscreteRV})::Dict
	# Note: Currently only for Boolean RVs
	@assert all(x -> range(x) == [true, false], args)

	non_counted = setdiff(rvs(f), args)
	non_counted_pos = [rvpos(f, rv) for rv in non_counted]
	histograms = Dict()
	for c in Iterators.product(map(x -> range(x), rvs(f))...)
		c = collect(c)
		p = potential(f, c)
		counts = [0, 0]
		non_counted_vals = []
		for pos in eachindex(c)
			if pos in non_counted_pos
				push!(non_counted_vals, c[pos])
			else
				# Note: Only for Boolean RVs
				if c[pos] == true
					counts[1] += 1
				else
					counts[2] += 1
				end
			end
		end
		key = isempty(non_counted_vals) ? (counts,) : (counts, non_counted_vals...)
		if !haskey(histograms, key)
			histograms[key] = Multiset()
		end
		push!(histograms[key], p)
	end
	
	return histograms
end

"""
	buckets_ordered(f::DiscreteFactor, dosort::Bool)::Tuple{OrderedDict, Dict}

Return a tuple containing the buckets (in order of ascending degree of
freedom if `dosort` is `true`) and a dictionary mapping each bucket to the
corresponding configurations (assignments of values to the arguments of `f`).
"""
function buckets_ordered(f::DiscreteFactor, dosort::Bool)::Tuple{OrderedDict, Dict}
	# Note: Currently only for Boolean RVs
	@assert all(x -> range(x) == [true, false], rvs(f))
	buckets = Dict()
	bucket_assignments = Dict()
	for c in Base.Iterators.product(map(x -> range(x), rvs(f))...)
		c_as_bool = c
		c = collect(c)
		p = potential(f, c)
		counts = [0, 0]
		for pos in eachindex(c)
			# Note: Only for Boolean RVs
			if c[pos] == true
				counts[1] += 1
			else
				counts[2] += 1
			end
		end
		!haskey(buckets, counts) && (buckets[counts] = [])
		!haskey(bucket_assignments, counts) && (bucket_assignments[counts] = [])
		push!(buckets[counts], p)
		push!(bucket_assignments[counts], c_as_bool)
	end

	if dosort
		degs_of_freedom = Dict()
		for (c, p) in pairs(buckets)
			degs_of_freedom[c] = degree_of_freedom(p)
		end
		sorted_pairs = sort(collect(pairs(buckets)), by=x-> degs_of_freedom[x[1]], rev = false)
		return OrderedDict(sorted_pairs), bucket_assignments
	else
		return OrderedDict(buckets), bucket_assignments
	end
end

"""
	degree_of_freedom(values::Vector)::Int

Compute the degree of freedom of a list of values.
"""
function degree_of_freedom(values::Vector)::Int
	prod = 1
	for val in unique(values)
		prod *= count(x -> x == val, values)
	end
	return prod
end

"""
	valuepositions(row::Tuple)::Dict

Return a dictionary that maps each value in `row` to the positions where it
occurs in `row`.
"""
function valuepositions(row::Tuple)::Dict
	dict = Dict()
	for val in unique(row)
		dict[val] = findall(x -> x == val, row)
	end
	return dict
end

"""
	print_buckets(buckets::Dict, io::IO = stdout)

Print the buckets of a factor `f` on the given output stream `io`.
"""
function print_buckets(buckets::OrderedDict, io::IO = stdout)
	for b in sort(collect(keys(buckets)), rev=true)
		print(io, string(b, " => ", join(buckets[b], ", "), "\n"))
	end
	print(io, "\n")
end