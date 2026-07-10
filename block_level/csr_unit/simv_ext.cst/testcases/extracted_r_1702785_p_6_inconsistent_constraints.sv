class c_1702785_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702785_6;
    c_1702785_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z0zxz0xxz1z111x10x01zzx1zxzzx0zxzzxxzzxzzxxxxxxzxxxzzxxxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
