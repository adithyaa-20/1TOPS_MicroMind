class c_1700129_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700129_6;
    c_1700129_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x101x11z101z0zx1xxz110001x100zzxzzxzxxxxxxzxxzzxxxzxxxxzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
