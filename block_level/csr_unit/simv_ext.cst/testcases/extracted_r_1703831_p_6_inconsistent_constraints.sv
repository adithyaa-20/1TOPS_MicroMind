class c_1703831_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703831_6;
    c_1703831_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zx1z1zzx1z1zz0zzz0x00x1z10x0zzxxxxzzzzxzzxzzzzxzxxzxxxzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
