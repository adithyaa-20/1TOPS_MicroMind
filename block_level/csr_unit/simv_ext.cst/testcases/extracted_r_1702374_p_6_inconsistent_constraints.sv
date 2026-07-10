class c_1702374_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702374_6;
    c_1702374_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1x000x0xxxz1x1x11xx10x1x0xzx0xzxxzzzzxzxzzxzzxxxzxxxxxzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
