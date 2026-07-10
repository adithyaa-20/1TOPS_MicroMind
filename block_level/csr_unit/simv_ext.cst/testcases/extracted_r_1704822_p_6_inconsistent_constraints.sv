class c_1704822_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704822_6;
    c_1704822_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx000z1zxxzxxz1xz111010z01100zzzxxxzxzxxxzxxzxzxxxxzzzzzzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
