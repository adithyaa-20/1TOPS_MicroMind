class c_74_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_74_5;
    c_74_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00zz11xz1xx1z00x0zz0x00xz1xx1x1zxxxzzzxxxzzxzzxxzxxzxzxxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
