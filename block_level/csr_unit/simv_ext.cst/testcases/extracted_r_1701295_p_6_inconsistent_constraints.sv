class c_1701295_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701295_6;
    c_1701295_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11z0z1z100z011zx0zx011xx11zz0x0zzxzxxzxxzxzzzxxxzxxxzzzzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
