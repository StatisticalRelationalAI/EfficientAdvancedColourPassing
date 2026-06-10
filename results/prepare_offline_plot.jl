using Statistics

@isdefined(nanos_to_millis) || include(string(@__DIR__, "/../src/helper.jl"))

"""
	prepare_times(file::String, type::Symbol)

Parse the times of the BLOG inference output, build the average number of
queries needed to amortise the additional offline overhead and write the
results into a new `.csv` file.
The parameter `type` is either `:inter` or `:intra` and specifies the type of
the instances.
"""
function prepare_times(file::String, type::Symbol)
	@assert type in [:inter, :intra] "Unsupported type '$type' in evaluation!"

	if !isfile(file)
		@warn "File '$file' does not exist and is ignored."
		return
	end

	new_file = replace(file, ".csv" => "-offline-prepared.csv")
	if isfile(new_file)
		@warn "File '$new_file' already exists and is ignored."
		return
	end

	timeouts = filter_timeouts(file)
	file_cleaned = file
	if !isempty(timeouts)
		new_lines = []
		open(file, "r") do io
			for line in readlines(io)
				line_split = split(line, ",")
				if line_split[2] in timeouts
					@assert length(line_split) == 28
					new_line = join(vcat(line_split[1:7], fill(-1, 14)), ",")
					push!(new_lines, string(new_line, "\n"))
					push!(new_lines, string(join(line_split[8:end], ","), "\n"))
				else
					push!(new_lines, string(line, "\n"))
				end
			end
		end

		file_cleaned = replace(file, ".csv" => "_cleaned.csv")
		open(file_cleaned, "w") do io
			for line in new_lines
				write(io, line)
			end
		end
	end

	is_inter = type == :inter
	averages = Dict()
	open(file_cleaned, "r") do io
		readline(io) # Remove header
		for line in readlines(io)
			cols = split(line, ",")
			name = cols[2]
			parse(Float64, cols[12]) > 0 || continue # Skip timeouts
			cp_algo = endswith(name, "-ccp") ? "ccp" : (endswith(name, "-acp") ? "acp" : "cp")
			time = nanos_to_millis(parse(Float64, cols[12]))
			d = match(r"d1?=(\d+)-", name)[1]
			if is_inter
				p = match(r"p=(\d+)-", name)[1]
			else
				p = split(name, "-")[2]
			end
			haskey(averages, p) || (averages[p] = Dict())
			haskey(averages[p], d) || (averages[p][d] = Dict())
			haskey(averages[p][d], cp_algo) || (averages[p][d][cp_algo] = [])
			push!(averages[p][d][cp_algo], time)
		end
	end

	offline_times = Dict()
	open(replace(file, "_stats" => ""), "r") do io
		readline(io) # Remove header
		# CP runtime is the same for all queries, so we can skip duplicates
		done = Set{String}()
		for line in readlines(io)
			cols = split(line, ",")
			name = cols[1]
			(replace(name, r"-q\d-" => "") in done) && continue
			if is_inter
				p = match(r"p=(\d+)-", name)[1]
			else
				p = split(name, "-")[2]
			end
			d = match(r"d1?=(\d+)-", name)[1]
			cp_algo = cols[3] == "color_passing" ? "cp" : (cols[3] == "commutative_color_passing!" ? "ccp" : "acp")
			time = parse(Float64, cols[17])

			haskey(offline_times, p) || (offline_times[p] = Dict())
			haskey(offline_times[p], d) || (offline_times[p][d] = Dict())
			haskey(offline_times[p][d], cp_algo) || (offline_times[p][d][cp_algo] = [])
			push!(offline_times[p][d][cp_algo], time)

			push!(done, replace(name, r"-q\d-a?c?cp" => ""))
		end
	end

	open(replace(new_file, ".csv" => "-times.csv"), "a") do io
		pk = is_inter ? "p" : "k"
		write(io, "d,$pk,algo,min_time,max_time,mean_time,median_time,std\n")
		for (p, ds) in offline_times
			for (d, algos) in ds
				for (algo, times) in algos
					write(io, string(
						parse(Int, d), ",",
						parse(Int, p), ",",
						algo, ",",
						minimum(times), ",",
						maximum(times), ",",
						mean(times), ",",
						median(times), ",",
						std(times), "\n"
					))
				end
			end
		end
	end

	open(new_file, "a") do io
		pk = is_inter ? "p" : "k"
		write(io, "algo,d,$pk,min_alpha,max_alpha,mean_alpha,median_alpha,std\n")
		for (p, ds) in averages
			for (d, _) in ds
				for algo in ["ccp", "acp"]
					gain = averages[p][d]["cp"] .- averages[p][d][algo]
					overhead = offline_times[p][d][algo] .- offline_times[p][d]["cp"]
					alphas = round.(overhead ./ gain, digits=2)
					s = string(
						algo, ",",
						parse(Int, d), ",",
						parse(Int, p), ",",
						minimum(alphas), ",",
						maximum(alphas), ",",
						mean(alphas), ",",
						median(alphas), ",",
						std(alphas), "\n"
					)
					write(io, s)
				end
			end
		end
	end
end

"""
	filter_timeouts(file::String)::Vector{String}

Return all file names for which a timeout occurred.
"""
function filter_timeouts(file::String)::Vector{String}
	res_file = replace(file, "_stats" => "")
	timeouts = []

	open(res_file, "r") do io
		readline(io) # Remove header
		for line in readlines(io)
			cols = split(line, ",")
			name = cols[1]
			is_timeout = cols[17] == "timeout"
			is_timeout && push!(timeouts, name)
		end
	end

	return timeouts
end


prepare_times(string(@__DIR__, "/results-inter_stats.csv"), :inter)
prepare_times(string(@__DIR__, "/results-intra_stats.csv"), :intra)