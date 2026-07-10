class c_1702987_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702987_6;
    c_1702987_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xxxz1z11x1zzxzx01x1z010z1xz1zxzzzxzxxxxzxxzxxxzxxxzxxzzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
