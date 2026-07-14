class c_113_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_113_5;
    c_113_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01100xx11zz1xxx1zzz1z1xx0xx01011xzzzxxzzzzzzxxxzxzxzzxxxxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
