class c_1701243_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701243_6;
    c_1701243_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz101x1xzzx1x10zx0z001111x1zz11xxxzxxzzzzxzzxzxzxzzzzzzxzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
