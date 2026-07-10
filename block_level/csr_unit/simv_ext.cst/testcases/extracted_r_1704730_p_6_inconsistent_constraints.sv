class c_1704730_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704730_6;
    c_1704730_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zzz000101zx01x0xx110xz1x0zx0zxzzzxzxxxzzxzzzzxxxxxxzxzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
