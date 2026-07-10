class c_1703310_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703310_6;
    c_1703310_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx01z111x0zx0xxzxz1xzzx0zxz0zx0xxxxxxzzxxxxxxzzxzzzxxxzzzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
