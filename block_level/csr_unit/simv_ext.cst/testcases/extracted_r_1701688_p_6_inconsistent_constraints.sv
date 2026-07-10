class c_1701688_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701688_6;
    c_1701688_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxxzxzzz11zxxzx1zzzxx00x1zzzx11zxzxxzzzzzxzxzzxxzzxxzzzzxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
