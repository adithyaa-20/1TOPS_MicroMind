class c_1703486_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703486_6;
    c_1703486_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz01z1z0zz1zz0zxz011zx01zzxx11x0zxzxxzxxzzzxzzzzxxxxxzzxxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
