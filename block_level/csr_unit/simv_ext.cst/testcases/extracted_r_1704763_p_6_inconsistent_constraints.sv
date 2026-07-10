class c_1704763_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704763_6;
    c_1704763_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzxz1zx10z0x01x1xx000x1zz0100xxzzzzxxxxxxzxzxxzzzzzzxxxxxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
