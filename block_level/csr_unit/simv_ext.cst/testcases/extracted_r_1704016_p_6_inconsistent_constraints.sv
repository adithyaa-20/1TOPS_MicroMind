class c_1704016_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704016_6;
    c_1704016_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx1z1xz1x0z101x1010z110z001z00xzzzxxxxzzzxxzxxzzxzzzxxxzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
