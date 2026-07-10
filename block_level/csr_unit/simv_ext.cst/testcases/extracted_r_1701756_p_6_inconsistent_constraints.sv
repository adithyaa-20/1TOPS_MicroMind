class c_1701756_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701756_6;
    c_1701756_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z1x10xz10xxz111xxxzzzz11z10x11xxzzzxzzxzzzxxxzzzzzzxxzxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
