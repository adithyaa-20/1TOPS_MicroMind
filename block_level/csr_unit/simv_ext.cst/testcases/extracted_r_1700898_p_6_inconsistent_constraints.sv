class c_1700898_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700898_6;
    c_1700898_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z010x0xxzx10z1xzxx01xx0z0110xxxxxxzzxxxzxxxxzzxxxzxxxxzxxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
