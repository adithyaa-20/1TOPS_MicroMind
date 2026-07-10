class c_1702217_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702217_6;
    c_1702217_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz0zx0z101z01zxxz1100xx1z1z1xz1zxzxzxzxxxxxzzzzzzzxzzxzzxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
