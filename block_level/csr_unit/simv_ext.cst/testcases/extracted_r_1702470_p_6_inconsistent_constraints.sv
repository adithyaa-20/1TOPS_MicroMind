class c_1702470_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702470_6;
    c_1702470_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z1011x0x0zzxzzzzzx0z0z11z0100zzzzxzzzxzzzxzzzxxxxxzzxxxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
