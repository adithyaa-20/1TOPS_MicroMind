class c_1700178_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700178_6;
    c_1700178_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z111010z011z1z0x000z010z1z10zzxxxzxxxxxxzzxxzzzzzzzzzzxxzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
