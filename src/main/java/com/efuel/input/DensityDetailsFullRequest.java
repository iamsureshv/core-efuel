package com.efuel.input;

import java.util.List;

import lombok.Data;

@Data
public class DensityDetailsFullRequest {
	private DensityDetailsRequest densityDetailsRequest;
	private List<TankerDetailsRequest> tankerDetailsRequests;
	private ReciptDetailsreq reciptDetailsreq;
	private PredecantationdensityReq predecantationdensityReq;
	private PostDecantationDensityReq postDecantationDensityReq;
}
