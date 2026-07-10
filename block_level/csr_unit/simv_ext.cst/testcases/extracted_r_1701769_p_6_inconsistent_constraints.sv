class c_1701769_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701769_6;
    c_1701769_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01xxx1xx0x10xxz1xx0x100z0010z0xzzxzzxzxxzzzzzxxxzxzxxzzxzxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
