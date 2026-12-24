\name{mix_split_plot_design}
\alias{mix_split_plot_design}
\title{Construct replicated whole plots in complete blocks}
\usage{mix_split_plot_design(spec, process, hard_to_change, blocks=2L, whole_plot_reps=1L,
base_type="simplex_centroid", degree=2L, randomize=TRUE, seed=1L)}
\arguments{
\item{spec}{Mixture specification.}
\item{process}{Named numeric process levels.}
\item{hard_to_change}{Hard-to-change process variable names.}
\item{blocks}{Number of complete independent blocks.}
\item{whole_plot_reps}{Independent whole plots per hard-setting within block.}
\item{base_type}{Base mixture design.}
\item{degree}{Lattice degree.}
\item{randomize}{Randomize whole plots and subplots at their proper levels.}
\item{seed}{Random seed.}
}
\description{Construct a complete crossed design with independent whole-plot units and hierarchical randomization.}
\value{A mix_design object.}
\examples{
sp <- mix_spec(c("A", "B", "C"))
d <- mix_split_plot_design(sp, list(temp = c(20, 40)), "temp",
  blocks = 3, whole_plot_reps = 2, seed = 2)
head(d$data)
}
