class c_1704162_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704162_6;
    c_1704162_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0110011001001x111110z1xxz001z1zzzxxxxxxxzxxzzzxxzxxzxzzzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
