class c_1701154_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701154_6;
    c_1701154_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xxzxz11000xxxzxzzzx0x1x0xz111zxzzzxxxzxxzxzzxxzzxzzzzzzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
