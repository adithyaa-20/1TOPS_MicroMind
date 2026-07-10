class c_1703493_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703493_6;
    c_1703493_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx100x0zzz0zx0z1z01x01zz1zz0zx1xxzxxzzzxxxxzzxzzxzzzxxzzzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
