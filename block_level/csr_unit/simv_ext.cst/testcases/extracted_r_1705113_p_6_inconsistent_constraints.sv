class c_1705113_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705113_6;
    c_1705113_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111x011x111000xx1zx100xzz1xxzzzxxxxzxzzxxzzxxzzxxxxzzxxxzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
