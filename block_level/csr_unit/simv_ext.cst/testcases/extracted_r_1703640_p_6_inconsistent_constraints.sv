class c_1703640_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703640_6;
    c_1703640_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xzzz101x011x0x0zzx1x0zxx1zx0xxxxxzzzxzzxzxxzzzzxxxxxxzzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
