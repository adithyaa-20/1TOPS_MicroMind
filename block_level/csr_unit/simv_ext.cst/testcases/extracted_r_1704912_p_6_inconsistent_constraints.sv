class c_1704912_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704912_6;
    c_1704912_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00zzxx110xzzx10x1zx01xz0100xzzxxzxzzzzxzxxzzzzxxxzxzzzxxzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
