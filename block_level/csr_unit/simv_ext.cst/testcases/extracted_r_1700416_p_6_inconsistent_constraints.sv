class c_1700416_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700416_6;
    c_1700416_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xx00001xzzxz0z0z10zx1xxx01z0zxxxxxzxzzxzzxzzzxxzzxzxxxzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
