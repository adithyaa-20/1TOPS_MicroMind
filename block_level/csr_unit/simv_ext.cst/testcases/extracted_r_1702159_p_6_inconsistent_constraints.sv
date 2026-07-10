class c_1702159_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702159_6;
    c_1702159_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010xz11zz1010z01x1x1100xzzz0z1z1zxzxxxzzzxzzxxxxzzzzzzxxzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
