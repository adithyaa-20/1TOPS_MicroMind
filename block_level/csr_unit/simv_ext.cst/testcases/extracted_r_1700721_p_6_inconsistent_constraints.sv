class c_1700721_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700721_6;
    c_1700721_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001x0z0110zzxxx100z1100xzzxx0x0xzxzzxzxxxzxzxxzxxzzzzxzxxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
