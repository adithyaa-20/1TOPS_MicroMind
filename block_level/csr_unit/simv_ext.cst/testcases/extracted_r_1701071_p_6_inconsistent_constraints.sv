class c_1701071_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701071_6;
    c_1701071_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz00z1z1z1xzxz01z110x1xxxzz0zz0zzxxxxzzzxxzxzxzzxzzxxzxxzxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
