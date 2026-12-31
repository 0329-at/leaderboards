package jobs

type shape interface{ hit(x uint32) uint32 }

type adder struct{ state uint32 }

func (s *adder) hit(x uint32) uint32 {
	s.state += x
	return s.state >> 3
}

type scaler struct{ state uint32 }

func (s *scaler) hit(x uint32) uint32 {
	s.state = (s.state ^ x) * 31
	return s.state >> 5
}

type turner struct{ state uint32 }

func (s *turner) hit(x uint32) uint32 {
	s.state = (s.state<<5 | s.state>>27) + x
	return s.state
}

type counter struct{ state uint32 }

func (s *counter) hit(x uint32) uint32 {
	s.state++
	return s.state * x
}

type mixer struct{ state uint32 }

func (s *mixer) hit(x uint32) uint32 {
	s.state = (s.state + x) ^ s.state>>7
	return s.state >> 1
}

func newShape(x uint32) shape {
	switch x % 5 {
	case 0:
		return &adder{x}
	case 1:
		return &scaler{x}
	case 2:
		return &turner{x}
	case 3:
		return &counter{x}
	default:
		return &mixer{x}
	}
}

func shapes(x, steps uint32) uint32 {
	all := make([]shape, 1024)
	for i := range all {
		x = next(x)
		all[i] = newShape(x)
	}
	for range steps {
		x = next(x) ^ all[x>>12&1023].hit(x)
	}
	for _, s := range all {
		x = x*33 + s.hit(1)
	}
	return x
}
