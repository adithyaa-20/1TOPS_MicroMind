class c_1702146_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702146_6;
    c_1702146_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x000xxxz1xx011zzz0001101x01zx1z1zzzzzzzzzzxzzzxzzxxxxzzzzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
