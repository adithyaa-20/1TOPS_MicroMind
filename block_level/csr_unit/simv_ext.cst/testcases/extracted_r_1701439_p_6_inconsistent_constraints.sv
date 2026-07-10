class c_1701439_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701439_6;
    c_1701439_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx10zx11110x0zz01x0z011z1x1zx011xxzzxxxzxxzxzxxxxxxxzxxxzxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
