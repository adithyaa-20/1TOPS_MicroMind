class c_1702013_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702013_6;
    c_1702013_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxzx1x11x0z0z10z1xx10xzzx11xx01xxxzzzzxzzxxxzzxzzzxzzxxzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
