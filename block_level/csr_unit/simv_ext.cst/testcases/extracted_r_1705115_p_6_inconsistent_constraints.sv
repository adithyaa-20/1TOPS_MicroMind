class c_1705115_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705115_6;
    c_1705115_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x0zzz0xxzz0z1x00xz1xx101x1010zxxzxzzzxzzxxxxzzxzxxxxxxzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
