class c_347_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_347_5;
    c_347_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zxx10zz00xxzxzzxx00zx011zz0x01zxzxxxzzzxxzxzzzzxxzzxxxzzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
