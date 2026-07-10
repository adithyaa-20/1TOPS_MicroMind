class c_1704207_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704207_6;
    c_1704207_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz11z1zxz1x1xxzz1zzz01xz100xz00xzzxzxzxzzzzxxxzxzxxxzzxzzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
