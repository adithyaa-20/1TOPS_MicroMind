class c_1705026_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705026_6;
    c_1705026_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz01xx10xx01z1xx0zx0zz1xz1xx11x0zzxxzxxxzzzzxzzzzzzxzzxzzxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
