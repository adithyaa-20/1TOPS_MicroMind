class c_1701193_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701193_6;
    c_1701193_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x100xxx1xz1001x10xz00zzx01xzz0z0zxzzxzzzxxzxxzzxxxxzxxxxzzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
