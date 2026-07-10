class c_1701878_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701878_6;
    c_1701878_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z011xzz10000xz0x010z011000z0zzxxzzxxxzzzzxxxzzzxzzzzzxxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
