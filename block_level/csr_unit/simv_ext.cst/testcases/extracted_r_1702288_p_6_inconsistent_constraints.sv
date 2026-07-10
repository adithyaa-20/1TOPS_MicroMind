class c_1702288_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702288_6;
    c_1702288_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100x101z000x10010xzxz1z0x111z1x1xzzxxxzxxxxzxxzzzzxxzzzxzzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
