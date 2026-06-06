# filter_category

A small Ruby CLI that automatically sorts competitive-programming C++ solutions
into topic folders. It reads every `.cpp` file in a folder, asks Google's Gemini
model to classify each one by algorithm/data-structure topic, and moves the file
into a subfolder named after that topic.

## How it works

1. **Scrap** — [`Scrapper`](app/lib/file_scrapper.rb) collects every `.cpp` file in
   the target folder and reads its contents.
2. **Classify** — [`Api`](app/lib/api.rb) sends each file's name and content to the
   Gemini API and asks for the single best-fitting topic.
3. **Move** — [`FileManagement`](app/lib/file_management.rb) creates a subfolder for
   the returned topic (if needed) and moves the file into it.
4. **Report** — [`App`](app/app.rb) processes files through a queue and prints a
   summary of successes and failures at the end.

### Supported topics

```
arrays              binary_search        bit_manipulation     breadth_first_search
depth_first_search  dynamic_programming  greedy_algorithms    hash_tables
heaps               linked_lists         math                 queues
recursion           sorting_algorithms   stacks               strings
trees
```

Files the model classifies outside this list are skipped and left in place.

## Requirements

- Ruby 3.4.8 (see [`.ruby-version`](.ruby-version))
- Bundler
- A Google Gemini API key

## Setup

```sh
bundle install
```

Provide your Gemini API key either through a `.env` file (loaded via `dotenv`):

```sh
echo "API_KEY=your_gemini_api_key" > .env
```

or pass it on the command line with `--api-key`.

## Usage

```sh
ruby app/app.rb [options] <folder_path>
```

Options:

| Option | Description |
| --- | --- |
| `-p`, `--path=PATH` | Folder containing the `.cpp` files to categorize |
| `-k`, `--api-key=KEY` | Gemini API key (defaults to the `API_KEY` env var) |
| `-h`, `--help` | Show the help message |

The folder can also be passed as a plain positional argument.

### Examples

```sh
# Using a .env file for the API key, folder as positional argument
ruby app/app.rb ./solutions

# Passing both the path and key explicitly
ruby app/app.rb --path ./solutions --api-key your_gemini_api_key
```

Given a folder like:

```
solutions/
├── two_sum.cpp
├── merge_sort.cpp
└── fibonacci.cpp
```

after a run it becomes:

```
solutions/
├── hash_tables/
│   └── two_sum.cpp
├── sorting_algorithms/
│   └── merge_sort.cpp
└── dynamic_programming/
    └── fibonacci.cpp
```

Files that fail (network errors, unparseable responses, or unknown topics) are
left untouched and listed in the final report so you can re-run to retry them.

## Project structure

```
app/
├── app.rb                  # CLI entry point and orchestration
└── lib/
    ├── api.rb              # Gemini API client
    ├── file_scrapper.rb    # Reads .cpp files from the target folder
    └── file_management.rb  # Creates topic folders and moves files
```

## Development

[RuboCop](https://rubocop.org/) is included for linting:

```sh
bundle exec rubocop
```
