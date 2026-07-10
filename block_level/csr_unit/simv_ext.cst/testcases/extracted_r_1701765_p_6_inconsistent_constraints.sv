class c_1701765_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701765_6;
    c_1701765_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1110zzx11z0zz01zx00x0xz1zzxxxzzxxxzzzzzxzzxzzzzxxxzxzzzzxxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
