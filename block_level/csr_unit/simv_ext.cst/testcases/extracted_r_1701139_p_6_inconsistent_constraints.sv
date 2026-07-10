class c_1701139_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701139_6;
    c_1701139_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x000xx101010z1xz0zx0x0x0010x00zzxxxxxxzxzzxxzzxzzzzxxxzzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
