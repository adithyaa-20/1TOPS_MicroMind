class c_1703756_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703756_6;
    c_1703756_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x110x11x11zx0101z00z10zz00101zzzzzxxzzzxxzxxzxxxzzxzzxxzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
