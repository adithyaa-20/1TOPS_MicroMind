class c_1702787_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702787_6;
    c_1702787_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz10z00x11xzxx01x111z1x10xx1zx0zzxzxxxzxxzzxxxxxzzxxzxzzxxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
