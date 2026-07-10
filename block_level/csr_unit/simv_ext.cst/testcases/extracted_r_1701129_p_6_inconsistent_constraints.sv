class c_1701129_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701129_6;
    c_1701129_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx11xxxz1z0zx01z0z0110z000010xzzzzxxzzxxzxzzxzzxzzzxxxzzzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
