class c_1700865_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700865_6;
    c_1700865_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0z100z1zxzz1z1z1zzx100zx10x001zxzxxzzxxzxxxzzxxzxzxzxzzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
