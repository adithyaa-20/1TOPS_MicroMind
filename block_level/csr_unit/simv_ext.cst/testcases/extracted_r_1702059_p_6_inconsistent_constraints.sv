class c_1702059_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702059_6;
    c_1702059_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101x1x011xxx111zxxxzz0xzzz1xxxzzzzxzzxxxxxzzzzzxzzxxxzxxzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
